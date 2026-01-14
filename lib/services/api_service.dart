import '../models/locker_model.dart';
import '../models/file_model.dart';

abstract class ApiService {
  Future<List<LockerModel>> getLockers();

  Future<LockerModel> registerLocker(
    String lockerId,
    Map<String, dynamic> registrationData,
  );

  Future<bool> loginLocker(String lockerId, String password);

  Future<FileModel> uploadFile(
    String lockerId,
    Map<String, dynamic> encryptedFileData,
  );

  Future<List<FileModel>> getFiles(String lockerId);

  Future<bool> deleteFile(String lockerId, String fileId);

  Future<FileModel> editFile(String lockerId, String fileId, String newName);

  Future<Map<String, dynamic>> getFileData(String lockerId, String fileId);
}
