import 'dart:io';

import 'package:ffmpeg_kit_flutter_new_audio/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new_audio/return_code.dart';
import 'package:http/http.dart' as http;

/// Owns the temporary files for one playback. Release after the player stops.
class ConvertedCry {
  final Directory _directory;
  final String path;

  const ConvertedCry._(this._directory, this.path);

  Future<void> dispose() => _deleteTemporaryDirectory(_directory);
}

Future<ConvertedCry> convertCryToMp3(Uri uri) async {
  final directory = await Directory.systemTemp.createTemp('pokedex-cry-');
  final input = File('${directory.path}/cry.ogg');
  final output = File('${directory.path}/cry.mp3');

  try {
    final response = await http.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
      throw HttpException('No se pudo descargar el sonido.', uri: uri);
    }
    await input.writeAsBytes(response.bodyBytes);

    final session = await FFmpegKit.executeWithArguments([
      '-nostdin',
      '-f',
      'ogg',
      '-i',
      input.path,
      '-vn',
      '-ac',
      '1',
      '-ar',
      '44100',
      '-c:a',
      'libmp3lame',
      '-b:a',
      '96k',
      output.path,
    ]);
    if (!ReturnCode.isSuccess(await session.getReturnCode()) ||
        !await output.exists() ||
        await output.length() == 0) {
      throw const FormatException('No se pudo convertir el sonido a MP3.');
    }
    await input.delete();
    return ConvertedCry._(directory, output.path);
  } catch (_) {
    await _deleteTemporaryDirectory(directory);
    rethrow;
  }
}

Future<void> _deleteTemporaryDirectory(Directory directory) async {
  try {
    await directory.delete(recursive: true);
  } on FileSystemException {
    // Temporary files can also be purged by the OS.
  }
}
