import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:path/path.dart' as path;
import 'package:process_run/process_run.dart';
import 'package:open_file/open_file.dart';
import 'package:provider/provider.dart';
import 'package:kalkulator_vault/models/vault_item.dart';
import 'package:kalkulator_vault/services/admob_service.dart';
import 'package:video_thumbnail/video_thumbnail.dart';
import '../services/vault_service.dart';
import '../services/premium_service.dart';
import 'package:file_picker/file_picker.dart';
import 'video_player_screen.dart';
import 'premium_screen.dart';

class VaultScreen extends StatefulWidget {
  const VaultScreen({super.key});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  final VaultService _vaultService = VaultService();
  final AdmobService _admobService = AdmobService();
  List<VaultItem> _items = [];
  final Map<String, String> _videoThumbnails = {};

  @override
  void initState() {
    super.initState();
    _loadItems();
    _admobService.createInterstitialAd();
  }

  Future<void> _loadItems() async {
    final items = await _vaultService.getVaultItems();
    if (mounted) {
      setState(() {
        _items = items;
      });
    }
    for (final item in items) {
      _generateVideoThumbnail(item);
    }
  }

  Future<void> _addImage() async {
    final status = await Permission.photos.request();
    if (status.isGranted) {
      final picker = ImagePicker();
      final image = await picker.pickImage(source: ImageSource.gallery);
      if (image != null) {
        final directory = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}.jpg';
        final savedImage = File('${directory.path}/$fileName');
        await File(image.path).copy(savedImage.path);

        final item = VaultItem(
          id: DateTime.now().toString(),
          name: fileName,
          path: savedImage.path,
          type: 'image',
          createdAt: DateTime.now(),
        );

        await _vaultService.addVaultItem(item);
        _loadItems();
        _admobService.showInterstitialAd();
      }
    }
  }

  Future<void> _generateVideoThumbnail(VaultItem item) async {
    if (item.type != 'video' || _videoThumbnails.containsKey(item.id)) {
      return;
    }
    final thumbnailPath = await VideoThumbnail.thumbnailFile(
      video: item.path,
      thumbnailPath: (await getTemporaryDirectory()).path,
      imageFormat: ImageFormat.WEBP,
      quality: 75,
    );
    if (mounted && thumbnailPath != null) {
      setState(() {
        _videoThumbnails[item.id] = thumbnailPath;
      });
    }
  }

  Future<void> _addVideo() async {
    final status = await Permission.photos.request();
    if (status.isGranted) {
      final picker = ImagePicker();
      final video = await picker.pickVideo(source: ImageSource.gallery);
      if (video != null) {
        final directory = await getApplicationDocumentsDirectory();
        final fileName = '${DateTime.now().millisecondsSinceEpoch}_${video.name}';
        final savedVideo = File('${directory.path}/$fileName');
        await File(video.path).copy(savedVideo.path);

        final item = VaultItem(
          id: DateTime.now().toString(),
          name: fileName,
          path: savedVideo.path,
          type: 'video',
          createdAt: DateTime.now(),
        );

        await _vaultService.addVaultItem(item);
        _loadItems();
        _admobService.showInterstitialAd();
      }
    }
  }

  Future<void> _addFile() async {
    final result = await FilePicker.platform.pickFiles();
    if (result != null && result.files.single.path != null) {
      final sourceFile = File(result.files.single.path!);
      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${result.files.single.name}';
      final savedFile = File('${directory.path}/$fileName');
      await sourceFile.copy(savedFile.path);

      final item = VaultItem(
        id: DateTime.now().toString(),
        name: fileName,
        path: savedFile.path,
        type: 'file',
        createdAt: DateTime.now(),
      );

      await _vaultService.addVaultItem(item);
      _loadItems();
      _admobService.showInterstitialAd();
    }
  }

  Future<void> _addApk() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: ['apk'],
    );
    if (result != null && result.files.single.path != null) {
      final sourceFile = File(result.files.single.path!);
      final directory = await getApplicationDocumentsDirectory();
      final fileName = '${DateTime.now().millisecondsSinceEpoch}_${result.files.single.name}';
      final savedFile = File('${directory.path}/$fileName');
      await sourceFile.copy(savedFile.path);

      final item = VaultItem(
        id: DateTime.now().toString(),
        name: fileName,
        path: savedFile.path,
        type: 'apk',
        createdAt: DateTime.now(),
      );

      await _vaultService.addVaultItem(item);
      _loadItems();
      _admobService.showInterstitialAd();
    }
  }

  Future<void> _deleteItem(VaultItem item) async {
    await _vaultService.removeVaultItem(item.id);
    final file = File(item.path);
    if (await file.exists()) {
      await file.delete();
    }
    _loadItems();
  }

  Future<void> _downloadItem(VaultItem item) async {
    try {
      final file = File(item.path);
      if (await file.exists()) {
        // Coba beberapa path untuk folder Download
        Directory? downloadsDir;
        
        // Coba path standard Android
        final standardPath = Directory('/storage/emulated/0/Download');
        if (await standardPath.exists()) {
          downloadsDir = standardPath;
        } else {
          // Fallback ke external storage directory
          try {
            final externalDir = await getExternalStorageDirectory();
            if (externalDir != null) {
              downloadsDir = Directory('${externalDir.parent.path}/Download');
              if (!await downloadsDir.exists()) {
                await downloadsDir.create(recursive: true);
              }
            }
          } catch (e) {
            // Jika masih gagal, gunakan path standard dan buat folder
            downloadsDir = standardPath;
          }
        }
        
        if (downloadsDir == null) {
          downloadsDir = standardPath;
        }
        
        if (!await downloadsDir.exists()) {
          await downloadsDir.create(recursive: true);
        }

        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final extension = path.extension(item.path);
        final fileName = 'Vault_$timestamp$extension';
        final savedFile = File('${downloadsDir.path}/$fileName');

        await file.copy(savedFile.path);

        if (!mounted) return;

        final typeString = item.type == 'image'
            ? 'Gambar'
            : (item.type == 'video'
                ? 'Video'
                : (item.type == 'apk' ? 'APK' : 'File'));

        // Untuk APK, langsung buka installer setelah download
        if (item.type == 'apk') {
          try {
            final result = await OpenFile.open(savedFile.path);
            if (result.type == ResultType.done) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('APK berhasil diunduh dan installer dibuka'),
                  backgroundColor: Colors.green,
                  duration: Duration(seconds: 2),
                ),
              );
            } else {
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('APK berhasil diunduh. Error membuka installer: ${result.message}'),
                  backgroundColor: Colors.orange,
                  duration: const Duration(seconds: 3),
                  action: SnackBarAction(
                    label: 'Buka',
                    textColor: Colors.white,
                    onPressed: () async {
                      await OpenFile.open(savedFile.path);
                    },
                  ),
                ),
              );
            }
          } catch (e) {
            if (!mounted) return;
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('APK berhasil diunduh. Error: ${e.toString()}'),
                backgroundColor: Colors.orange,
                duration: const Duration(seconds: 3),
                action: SnackBarAction(
                  label: 'Buka',
                  textColor: Colors.white,
                  onPressed: () async {
                    await OpenFile.open(savedFile.path);
                  },
                ),
              ),
            );
          }
        } else {
          // Untuk file lain, tampilkan snackbar dengan tombol buka
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('$typeString berhasil disimpan ke folder Unduhan'),
              backgroundColor: Colors.green,
              duration: const Duration(seconds: 3),
              action: SnackBarAction(
                label: 'Buka',
                textColor: Colors.white,
                onPressed: () async {
                  try {
                    final result = await OpenFile.open(savedFile.path);
                    if (result.type != ResultType.done) {
                      if (!mounted) return;
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Error: ${result.message}'),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Error: ${e.toString()}'),
                        backgroundColor: Colors.red,
                      ),
                    );
                  }
                },
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final premiumService = Provider.of<PremiumService>(context, listen: false);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('Vault'),
        backgroundColor: Colors.blue.shade900,
        actions: [
          // Premium badge or button
          Consumer<PremiumService>(
            builder: (context, premium, child) {
              if (premium.isPremium) {
                return Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: IconButton(
                    icon: const Icon(Icons.workspace_premium, color: Colors.amber),
                    tooltip: 'Premium Aktif',
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PremiumScreen(),
                        ),
                      );
                    },
                  ),
                );
              }
              return IconButton(
                icon: const Icon(Icons.star_outline),
                tooltip: 'Upgrade ke Premium',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const PremiumScreen(),
                    ),
                  );
                },
              );
            },
          ),
        ],
      ),
      body: _items.isEmpty
          ? const Center(
              child: Text(
                'Tidak ada file tersembunyi',
                style: TextStyle(fontSize: 18),
              ),
            )
          : ListView.builder(
              itemCount: _items.length,
              itemBuilder: (context, index) {
                final item = _items[index];
                return ListTile(
                  leading: SizedBox(
                    width: 50,
                    height: 50,
                    child: Builder(
                      builder: (context) {
                        if (item.type == 'image') {
                          return Image.file(
                            File(item.path),
                            fit: BoxFit.cover,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.image, size: 40),
                          );
                        }
                        if (item.type == 'video') {
                          final thumbnailPath = _videoThumbnails[item.id];
                          if (thumbnailPath != null) {
                            return Image.file(
                              File(thumbnailPath),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const Icon(Icons.movie, size: 40),
                            );
                          }
                          return const Icon(Icons.movie, size: 40);
                        }
                        if (item.type == 'apk') {
                          return const Icon(Icons.android, size: 40);
                        }
                        return const Icon(Icons.insert_drive_file, size: 40);
                      },
                    ),
                  ),
                  title: Text(item.name, overflow: TextOverflow.ellipsis),
                  subtitle: Text(
                    'Ditambahkan: ${item.createdAt.toString().split('.')[0]}',
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.download),
                        onPressed: () => _downloadItem(item),
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () => _deleteItem(item),
                      ),
                    ],
                  ),
                  onTap: () {
                    _admobService.showInterstitialAd(onAdDismissed: () {
                      if (!mounted) return;
                      if (item.type == 'image') {
                        showDialog(
                          context: context,
                          builder: (context) => Dialog(
                            child: Image.file(File(item.path)),
                          ),
                        );
                      } else if (item.type == 'video') {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                VideoPlayerScreen(videoPath: item.path),
                          ),
                        );
                      } else {
                        OpenFile.open(item.path);
                      }
                    });
                  },
                );
              },
            ),
      floatingActionButton: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _addImage,
            backgroundColor: Colors.blue,
            child: const Icon(Icons.image),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: _addVideo,
            backgroundColor: Colors.green,
            child: const Icon(Icons.video_library),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: _addFile,
            backgroundColor: Colors.orange,
            child: const Icon(Icons.attach_file),
          ),
          const SizedBox(height: 16),
          FloatingActionButton(
            onPressed: _addApk,
            backgroundColor: Colors.purple,
            child: const Icon(Icons.android),
          ),
        ],
      ),
    );
  }
}