import 'package:flutter/material.dart';

import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';
import 'package:url_launcher/url_launcher.dart';
import 'package:open_file/open_file.dart';
import 'package:cryptography/cryptography.dart';
import 'dart:math';
import 'file_picker_page.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'login_page.dart';


class HomePage extends StatefulWidget {
  final String? password;
  HomePage({Key? key, this.password}) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Debug print helper for encryption/decryption
  void _debugPrintBytes(String label, List<int> bytes) {
    print('$label: ${bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}');
  }

  @override
  void initState() {
    super.initState();
    _refreshFileList();
  }
  // final List<String> files = [];
  final List<_FileInfo> files = [];

  final int _saltLength = 16;
  final int _iterations = 100000;
  final pbkdf2 = Pbkdf2(
    macAlgorithm: Hmac.sha256(),
    iterations: 100000,
    bits: 256,
  );

  // Derive key from password and salt
  Future<SecretKey> _deriveKey(String password, List<int> salt) async {
    return await pbkdf2.deriveKey(
      secretKey: SecretKey(password.codeUnits),
      nonce: salt,
    );
  }

  Future<void> _refreshFileList() async {
    try {
      final storage = Supabase.instance.client.storage;
      final response = await storage.from('files').list();
      setState(() {
        files.clear();
        if (response != null && response is List) {
          for (final item in response) {
            if (item.name != null) {
              files.add(_FileInfo(
                name: item.name,
                size: item.metadata?['size'] != null ? int.tryParse(item.metadata!['size'].toString()) : null,
                lastModified: item.createdAt != null ? DateTime.tryParse(item.createdAt.toString()) : null,
              ));
            }
          }
        }
      });
    } catch (e) {
      // Optionally handle error
    }
  }

  Future<void> _deleteFileFromSupabase(String fileName) async {
    setState(() {
      _uploadStatus = null;
    });
    try {
      final storage = Supabase.instance.client.storage;
      final response = await storage.from('files').remove([fileName]);
      setState(() {
        files.remove(fileName);
        _uploadStatus = response.isEmpty ? 'Delete failed.' : 'File deleted.';
      });
      await _refreshFileList();
    } catch (e) {
      setState(() {
        _uploadStatus = 'Delete error: $e';
      });
    }
  }

  Future<void> _openFileFromSupabase(String fileName) async {
    try {
      final storage = Supabase.instance.client.storage;
      final response = await storage.from('files').download(fileName);
      if (response != null && widget.password != null && widget.password!.isNotEmpty) {
        // Extract salt, nonce, mac, ciphertext
        final salt = response.sublist(0, _saltLength);
        final nonce = response.sublist(_saltLength, _saltLength + 12);
        final macBytes = response.sublist(_saltLength + 12, _saltLength + 28);
        final mac = Mac(macBytes);
        final cipherText = response.sublist(_saltLength + 28);
        print('DECRYPT password: ${widget.password}');
        _debugPrintBytes('DECRYPT salt', salt);
        _debugPrintBytes('DECRYPT nonce', nonce);
        _debugPrintBytes('DECRYPT mac', macBytes);
        final key = await _deriveKey(widget.password!, salt);
        final keyBytes = await key.extractBytes();
        _debugPrintBytes('DECRYPT derivedKey', keyBytes);
        final algorithm = AesGcm.with256bits();
        final secretBox = SecretBox(
          cipherText,
          nonce: nonce,
          mac: mac,
        );
        try {
          final decrypted = await algorithm.decrypt(
            secretBox,
            secretKey: key,
          );
          final tempDir = Directory.systemTemp;
          final file = File('${tempDir.path}/$fileName');
          await file.writeAsBytes(decrypted);
          await OpenFile.open(file.path);
        } catch (e) {
          print('DECRYPT error: $e');
          setState(() {
            _uploadStatus = 'MAC/decrypt error: $e';
          });
        }
      } else {
        setState(() {
          _uploadStatus = 'Could not download file or password not set.';
        });
      }
    } catch (e) {
      setState(() {
        _uploadStatus = 'Open error: $e';
      });
    }
  }
  bool _uploading = false;
  String? _uploadStatus;

  Future<void> _uploadFileToSupabase(String filePath) async {
    setState(() {
      _uploading = true;
      _uploadStatus = null;
    });
    final file = File(filePath);
    final fileName = filePath.split(Platform.pathSeparator).last;
    try {
      if (widget.password == null || widget.password!.isEmpty) {
        setState(() {
          _uploadStatus = 'Encryption key not set.';
        });
        return;
      }
      // Generate a new salt for each file
      final salt = List<int>.generate(_saltLength, (_) => Random.secure().nextInt(256));
      print('ENCRYPT password: ${widget.password}');
      _debugPrintBytes('ENCRYPT salt', salt);
      final key = await _deriveKey(widget.password!, salt);
      final keyBytes = await key.extractBytes();
      _debugPrintBytes('ENCRYPT derivedKey', keyBytes);
      // Encrypt file bytes using AES-GCM
      final bytes = await file.readAsBytes();
      final algorithm = AesGcm.with256bits();
      final nonce = List<int>.generate(12, (_) => Random.secure().nextInt(256));
      _debugPrintBytes('ENCRYPT nonce', nonce);
      final secretBox = await algorithm.encrypt(
        bytes,
        secretKey: key,
        nonce: nonce,
      );
      // Store salt+nonce+mac+ciphertext
      final encryptedBytes = <int>[]
        ..addAll(salt)
        ..addAll(secretBox.nonce)
        ..addAll(secretBox.mac.bytes)
        ..addAll(secretBox.cipherText);
      print('ENCRYPT mac: ${secretBox.mac.bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join()}');
      print('ENCRYPT ciphertext length: ${secretBox.cipherText.length}');
      final encryptedFile = File('${file.parent.path}/enc_$fileName');
      await encryptedFile.writeAsBytes(encryptedBytes);

      final storage = Supabase.instance.client.storage;
      final response = await storage.from('files').upload(fileName, encryptedFile);
      if (response.isNotEmpty) {
        setState(() {
          files.add(_FileInfo(name: fileName));
          _uploadStatus = 'Upload successful!';
        });
        await _refreshFileList();
      } else {
        setState(() {
          _uploadStatus = 'Upload failed.';
        });
      }
      // Optionally delete the temp encrypted file
      await encryptedFile.delete();
    } catch (e) {
      setState(() {
        _uploadStatus = 'Error: $e';
      });
    } finally {
      setState(() {
        _uploading = false;
      });
    }
  }

  Future<void> _logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('username');
    await prefs.remove('password');
    if (mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => LoginPage()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'My Files',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: _refreshFileList,
            tooltip: 'Refresh',
          ),
          IconButton(
            icon: Icon(Icons.logout),
            onPressed: _logout,
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Column(
        children: [
          if (_uploading)
            const LinearProgressIndicator(),
          if (_uploadStatus != null)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Text(_uploadStatus!, style: TextStyle(color: Colors.white)),
            ),
          Expanded(
            child: files.isEmpty
                ? Center(
                    child: Text(
                      'No files uploaded yet.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 16),
                    itemCount: files.length,
                    separatorBuilder: (_, __) => SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final file = files[index];
                      return Container(
                        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.insert_drive_file, color: Theme.of(context).colorScheme.primary),
                            SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    file.name,
                                    style: TextStyle(color: Colors.white, fontSize: 16),
                                  ),
                                  if (file.size != null || file.lastModified != null)
                                    Row(
                                      children: [
                                        if (file.size != null)
                                          Text(
                                            _formatFileSize(file.size!),
                                            style: TextStyle(color: Colors.white70, fontSize: 12),
                                          ),
                                        if (file.size != null && file.lastModified != null)
                                          Text(' • ', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                        if (file.lastModified != null)
                                          Text(
                                            _formatDate(file.lastModified!),
                                            style: TextStyle(color: Colors.white70, fontSize: 12),
                                          ),
                                      ],
                                    ),
                                ],
                              ),
                            ),
                            PopupMenuButton<String>(
                              icon: Icon(Icons.more_vert, color: Color(0xFFB0B3B8)),
                              onSelected: (value) {
                                if (value == 'open') {
                                  _openFileFromSupabase(file.name);
                                } else if (value == 'delete') {
                                  _deleteFileFromSupabase(file.name);
                                }
                              },
                              itemBuilder: (context) => [
                                PopupMenuItem(
                                  value: 'open',
                                  child: Row(
                                    children: const [
                                      Icon(Icons.open_in_new, size: 18),
                                      SizedBox(width: 8),
                                      Text('Open'),
                                    ],
                                  ),
                                ),
                                PopupMenuItem(
                                  value: 'delete',
                                  child: Row(
                                    children: const [
                                      Icon(Icons.delete, size: 18),
                                      SizedBox(width: 8),
                                      Text('Delete'),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _uploading
            ? null
            : () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FilePickerPage(
                      onFileSelected: (filePath) {
                        Navigator.of(context).pop();
                        _uploadFileToSupabase(filePath);
                      },
                    ),
                  ),
                );
              },
        backgroundColor: Theme.of(context).colorScheme.primary,
        icon: Icon(Icons.upload_file, color: Colors.white),
        label: Text('Upload', style: TextStyle(color: Colors.white)),
      ),
    );
  }
}

class _FileInfo {
  final String name;
  final int? size;
  final DateTime? lastModified;
  _FileInfo({required this.name, this.size, this.lastModified});
}

String _formatFileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
  if (bytes < 1024 * 1024 * 1024) return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  return '${(bytes / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
}

String _formatDate(DateTime date) {
  return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
