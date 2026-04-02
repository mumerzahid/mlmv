import 'dart:async';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:fpdart/fpdart.dart';
import 'package:peer_support_mlmv/util/fpdart_ext.dart';
import 'package:peer_support_mlmv/util/theme.dart';
import 'package:stream_chat_flutter/stream_chat_flutter.dart';
import 'package:record/record.dart';

class BytesRecording {
  late StreamSubscription<Uint8List> sub;
  final BytesBuilder builder;
  final AudioRecorder record;

  BytesRecording(Stream<Uint8List> stream, this.record)
      : builder = BytesBuilder() {
    sub = stream.listen((data) {
      builder.add(data);
    });
  }

  Future<Uint8List> stop() async {
    await record.stop();
    await sub.cancel();
    return builder.takeBytes();
  }
}

const RECORD_FORMAT = AudioEncoder.pcm16bits;
const RECORD_FILE_EXT = "pcm";

enum RecordingFailure { permissionsDenied }

typedef RecordingResponse = Either<RecordingFailure, BytesRecording>;

Future<RecordingResponse> startRecording() async {
  final record = AudioRecorder();

  if (await record.hasPermission()) {
    final stream =
        await record.startStream(const RecordConfig(encoder: RECORD_FORMAT));
    final recording = BytesRecording(stream, record);

    return Ok(recording);
  }

  return const Err(RecordingFailure.permissionsDenied);
}

class RecordButton extends HookWidget {
  const RecordButton({
    super.key,
    required this.onRecordingComplete,
  });

  final void Function(Uint8List) onRecordingComplete;

  @override
  Widget build(BuildContext context) {
    final recording = useState<Future<RecordingResponse>?>(null);

    late final IconData icon;
    late final Color? color;
    if (recording.value != null) {
      icon = Icons.stop;
      color = AppTheme.darkRed.withValues(alpha:0.3);
    } else {
      color = StreamChatTheme.of(context).primaryIconTheme.color;
      icon = Icons.mic;
    }

    return Material(
      child: InkWell(
        onTap: () {
          var recordingState = recording.value;

          if (recordingState == null) {
            recording.value = startRecording();
          } else {
            recordingState.then((resp) async {
              switch (resp) {
                case Ok():
                  debugPrint("Recording success!");
                  final data = await resp.value.stop();
                  onRecordingComplete(data);
                case Err():
                  debugPrint("Recording error: ${resp.value}");
              }

              recording.value = null;
            });
          }
        },
        child: Icon(
          icon,
          color: color,
        ),
      ),
    );
  }
}
