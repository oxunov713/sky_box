// import '../models/locker_model.dart';
// import '../models/file_model.dart';
// import '../resources/mock_data.dart';
//
// class MockApiService {
//   Future<List<LockerModel>> fetchLockers() async {
//     await Future.delayed(const Duration(milliseconds: 500));
//     return MockData.getLockers();
//   }
//
//   Future<LockerModel?> fetchLocker(String id) async {
//     await Future.delayed(const Duration(milliseconds: 300));
//     try {
//       return MockData.getLockers().firstWhere((l) => l.id == id);
//     } catch (e) {
//       return null;
//     }
//   }
//
//   Future<List<FileModel>> fetchFiles(String lockerId) async {
//     await Future.delayed(const Duration(milliseconds: 400));
//     return MockData.getFilesForLocker(lockerId);
//   }
//
//   Future<LockerModel> rentLocker(
//       String lockerId,
//       String ownerName,
//       String phone,
//       int durationMonths,
//       String password, // foydalanuvchi paroli
//       ) async {
//     await Future.delayed(const Duration(milliseconds: 800));
//     final locker = await fetchLocker(lockerId);
//     if (locker == null) throw Exception('Locker not found');
//     if (locker.status != LockerStatus.available) {
//       throw Exception('Locker is not available');
//     }
//
//     return locker.copyWith(
//       status: LockerStatus.active,
//       ownerName: ownerName,
//       ownerId: 'user_${DateTime.now().millisecondsSinceEpoch}',
//       rentedAt: DateTime.now(),
//       expiresAt: DateTime.now().add(Duration(days: durationMonths * 30)),
//       passwordHash: password, // mock uchun plain, realda hash bo‘lishi kerak
//       failedAttempts: 0,
//       updatedAt: DateTime.now(),
//     );
//   }
//
//   Future<LockerModel> openLocker(String lockerId, String password) async {
//     await Future.delayed(const Duration(milliseconds: 600));
//     final locker = await fetchLocker(lockerId);
//     if (locker == null) throw Exception('Locker not found');
//
//     // parolni tekshirish
//     if (locker.passwordHash != password) {
//       final attempts = locker.failedAttempts + 1;
//       if (attempts >= 3) {
//         return locker.copyWith(
//           failedAttempts: attempts,
//           lockUntil: DateTime.now().add(const Duration(minutes: 15)),
//           updatedAt: DateTime.now(),
//         );
//       }
//       throw Exception('Invalid password');
//     }
//
//     // muvaffaqiyatli kirish
//     return locker.copyWith(
//       failedAttempts: 0,
//       updatedAt: DateTime.now(),
//     );
//   }
// }
