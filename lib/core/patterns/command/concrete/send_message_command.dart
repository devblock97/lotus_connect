import 'package:fpdart/fpdart.dart';
import 'package:image_picker/image_picker.dart';
import 'package:lotus_connect/core/errors/failure.dart';
import 'package:lotus_connect/core/patterns/command/chat_command.dart';
import 'package:lotus_connect/core/utils/typedefs.dart';
import 'package:lotus_connect/core/utils/utils.dart';
import 'package:lotus_connect/features/chat/data/models/file_upload_response_model.dart';
import 'package:lotus_connect/features/chat/domain/usecases/delete_local_message_usecase.dart';
import 'package:lotus_connect/features/chat/domain/usecases/send_message_usecase.dart';
import 'package:lotus_connect/features/chat/domain/usecases/upload_file_usecase.dart';
import 'package:lotus_connect/features/chat_core/domain/entities/message.dart';
import 'package:lotus_connect/features/chat_core/domain/usecases/save_local_message_usecase.dart';

class SendMessageCommand implements ChatCommand<Message> {
  SendMessageCommand({
    required this.conversationId,
    required this.text,
    required SendMessageUseCase sendMessageUseCase,
    required UploadFileUseCase uploadFileUseCase,
    required SaveLocalMessageUseCase saveLocalMessageUseCase,
    required DeleteLocalMessageUseCase deleteLocalMessageUseCase,
    this.replyToId,
    this.medias = const [],
    this.existingMessage,
  })  : _sendMessageUseCase = sendMessageUseCase,
        _uploadFileUseCase = uploadFileUseCase,
        _saveLocalMessageUseCase = saveLocalMessageUseCase,
        _deleteLocalMessageUseCase = deleteLocalMessageUseCase,
        id = existingMessage?.id ??
            DateTime.now().millisecondsSinceEpoch.toString();

  final String conversationId;
  final String text;
  final String? replyToId;
  final List<XFile> medias;
  final Message? existingMessage;

  final SendMessageUseCase _sendMessageUseCase;
  final UploadFileUseCase _uploadFileUseCase;
  final SaveLocalMessageUseCase _saveLocalMessageUseCase;
  final DeleteLocalMessageUseCase _deleteLocalMessageUseCase;

  /// Tracks latest optimistics state (including uploaded media URL s on partial progress)
  Message? _optimisticMessage;

  Message createOptimisticMessage() {
    if (existingMessage != null) {
      return existingMessage!.copyWith(
        status: MessageStatus.sending,
        isError: false,
      );
    }

    final localMediaModels = medias.map((f) {
      final path = f.path;
      final fileName = f.name.isNotEmpty ? f.name : path.split('/').last;
      final mime = f.mimeType ?? (isVideo(path) ? 'video/mp4' : 'image/jpeg');

      return MediaModel(
        url: path,
        fileName: fileName,
        fileSize: 0,
        mimeType: mime,
      );
    }).toList();

    return Message(
      id: id,
      conversationId: conversationId,
      role: MessageRole.user,
      content: text,
      timestamp: DateTime.now(),
      replyToId: replyToId,
      status: MessageStatus.sending,
      medias: localMediaModels,
    );
  }

  @override
  FutureResult<Message> execute() async {
    // Optimistically persist 'sending' message immdiately (triggers watchMessages)
    final optimistic = createOptimisticMessage();
    _optimisticMessage = optimistic;
    await _saveLocalMessageUseCase(
      SaveLocalMessageParam(message: optimistic),
    );

    try {
      // Determine local file paths to upload (from XFile list
      // or saved local MediaModels)
      final localPathsToUpload = <String>[
        if (medias.isNotEmpty)
          ...medias.map((f) => f.path)
        else if (existingMessage != null)
          ...existingMessage!.medias
              .where((m) => !isValidUrl(m.url))
              .map((m) => m.url),
      ];

      final alreadyUploadedMedias =
          existingMessage?.medias.where((m) => isValidUrl(m.url)).toList() ??
              <MediaModel>[];

      var mediaModels = alreadyUploadedMedias;

      if (localPathsToUpload.isNotEmpty) {
        final uploadResult = await _uploadFileUseCase(
          UploadFileParam(paths: localPathsToUpload),
        );

        final uploadFailureOrFiles = uploadResult
            .fold<Either<Failure, FileUploadResponseModel>>(left, right);

        if (uploadFailureOrFiles.isLeft()) {
          final failure = uploadFailureOrFiles.getLeft().toNullable()!;
          await undo();
          return left(failure);
        }

        final uploaded = uploadFailureOrFiles.getRight().toNullable();
        mediaModels = [
          ...alreadyUploadedMedias,
          ...(uploaded?.files ?? []).map(
            (f) => MediaModel(
              url: f.url,
              fileName: f.fileName,
              fileSize: f.fileSize,
              thumbnailUrl: f.thumbnailUrl,
              mimeType: f.mimeType,
            ),
          ),
        ];
      }

      // Checkpoint uploaded URLs so a failed send won't re-upload on retry
      _optimisticMessage = optimistic.copyWith(medias: mediaModels);

      // Dispatch message to remote server
      final sendResult = await _sendMessageUseCase(
        SendMessageParams(
          conversationId: conversationId,
          text: text,
          replyToId: replyToId,
          messageType: mediaModels.isNotEmpty ? 'image' : null,
          mediaItems: mediaModels,
        ),
      );

      // Reconcile on success or mark failed via undo()
      return await sendResult.fold((failure) async {
        await undo();
        return left(failure);
      }, (remoteMessage) async {
        await _deleteLocalMessageUseCase(id);
        await _saveLocalMessageUseCase(
          SaveLocalMessageParam(message: remoteMessage),
        );
        return right(remoteMessage);
      });
    } on Object catch (e) {
      await undo();
      return left(ServerFailure(e.toString()));
    }
  }

  @override
  final String id;

  @override
  Future<void> undo() async {
    final snapshot = _optimisticMessage;
    if (snapshot == null) return;

    await _saveLocalMessageUseCase(
      SaveLocalMessageParam(
        message: snapshot.copyWith(
          status: MessageStatus.failed,
          isError: true,
        ),
      ),
    );
  }
}
