import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'pages/edit_page.dart';
import 'providers/watermark_provider.dart';
import 'services/backup_excluder.dart';
import 'services/recent_photos_store.dart';
import 'services/recent_texts_store.dart';
import 'services/thumbnail_generator.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final packageInfo = await PackageInfo.fromPlatform();

  final prefs = await SharedPreferences.getInstance();
  final supportDir = await getApplicationSupportDirectory();
  final photosDir = Directory(p.join(supportDir.path, 'idmask_photos'));

  await photosDir.create(recursive: true);
  await BackupExcluder.exclude(photosDir.path);

  final provider = WatermarkProvider(
    photosStore: RecentPhotosStore(
      root: photosDir,
      prefs: prefs,
      thumbnailGenerator: DartUiThumbnailGenerator.generate,
    ),
    textsStore: RecentTextsStore(prefs: prefs),
  );
  await provider.loadFromStorage();

  runApp(
    ChangeNotifierProvider<WatermarkProvider>.value(
      value: provider,
      child: IdMaskApp(version: packageInfo.version),
    ),
  );
}

class IdMaskApp extends StatelessWidget {
  const IdMaskApp({super.key, required this.version});

  /// App 版本号，显示在标题栏。
  final String version;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '证件水印',
      // 调试构建也不显示右上角的 DEBUG 角标：截图与演示会直接用它。
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF1E6FD9),
        useMaterial3: true,
      ),
      home: EditPage(version: version),
    );
  }
}
