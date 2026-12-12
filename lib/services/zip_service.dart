import 'dart:io';
import 'package:archive/archive_io.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ZipService {
  static Future<File> zipDir(Directory dir) async {
    final tmp = await getTemporaryDirectory();
    final out = p.join(tmp.path, '${p.basename(dir.path)}.zip');
    final f = File(out);
    if (await f.exists()) await f.delete();
    final enc = ZipFileEncoder();
    enc.create(out);
    enc.addDirectory(dir, includeDirName: false);
    await enc.close();
    return File(out);
  }

  static Future<void> unzipTo(File zip, Directory target) async {
    if (!await target.exists()) await target.create(recursive: true);
    final arc = ZipDecoder().decodeBytes(await zip.readAsBytes());
    extractArchiveToDisk(arc, target.path);
  }
}
