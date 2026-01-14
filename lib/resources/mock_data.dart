// import '../models/locker_model.dart';
// import '../models/file_model.dart';
//
// class MockData {
//   static List<LockerModel> getLockers() {
//     final now = DateTime.now();
//
//     return [
//       // Premium lockerlar
//       LockerModel(
//         id: '1',
//         number: 'A001AA',
//         capacityGb: 10,
//         usedGb: 0.0,
//         price: 15000.0,
//         status: LockerStatus.available,
//         isPremium: true,
//         passwordHash: '',
//         createdAt: now.subtract(const Duration(days: 30)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//       LockerModel(
//         id: '2',
//         number: 'A777AA',
//         capacityGb: 20,
//         usedGb: 0.0,
//         price: 35000.0,
//         status: LockerStatus.available,
//         isPremium: true,
//         passwordHash: '',
//         createdAt: now.subtract(const Duration(days: 25)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//       LockerModel(
//         id: '3',
//         number: 'A999AA',
//         capacityGb: 50,
//         usedGb: 0.0,
//         price: 80000.0,
//         status: LockerStatus.available,
//         isPremium: true,
//         passwordHash: '',
//         createdAt: now.subtract(const Duration(days: 20)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//
//       // Active lockerlar (ijaraga olingan)
//       LockerModel(
//         id: '4',
//         number: 'B123BB',
//         capacityGb: 10,
//         usedGb: 5.3,
//         price: 12000.0,
//         status: LockerStatus.active,
//         ownerId: 'user_001',
//         ownerName: 'Alisher Navoiy',
//         rentedAt: now.subtract(const Duration(days: 15)),
//         expiresAt: now.add(const Duration(days: 15)),
//         passwordHash: '123456',
//         failedAttempts: 0,
//         createdAt: now.subtract(const Duration(days: 60)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//       LockerModel(
//         id: '5',
//         number: 'C456CC',
//         capacityGb: 20,
//         usedGb: 12.8,
//         price: 25000.0,
//         status: LockerStatus.active,
//         ownerId: 'user_002',
//         ownerName: 'Zulfiya Isroilova',
//         rentedAt: now.subtract(const Duration(days: 45)),
//         expiresAt: now.add(const Duration(days: 45)),
//         passwordHash: 'qwerty',
//         failedAttempts: 0,
//         createdAt: now.subtract(const Duration(days: 90)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//
//       // Oddiy available lockerlar
//       LockerModel(
//         id: '6',
//         number: 'D111DD',
//         capacityGb: 5,
//         usedGb: 0.0,
//         price: 8000.0,
//         status: LockerStatus.available,
//         passwordHash: '',
//         createdAt: now.subtract(const Duration(days: 10)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//       LockerModel(
//         id: '7',
//         number: 'E222EE',
//         capacityGb: 5,
//         usedGb: 0.0,
//         price: 8000.0,
//         status: LockerStatus.available,
//         passwordHash: '',
//         createdAt: now.subtract(const Duration(days: 8)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//       LockerModel(
//         id: '8',
//         number: 'F333FF',
//         capacityGb: 10,
//         usedGb: 0.0,
//         price: 15000.0,
//         status: LockerStatus.available,
//         passwordHash: '',
//         createdAt: now.subtract(const Duration(days: 5)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//       LockerModel(
//         id: '9',
//         number: 'G444GG',
//         capacityGb: 10,
//         usedGb: 0.0,
//         price: 15000.0,
//         status: LockerStatus.available,
//         passwordHash: '',
//         createdAt: now.subtract(const Duration(days: 3)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//       LockerModel(
//         id: '10',
//         number: 'H555HH',
//         capacityGb: 20,
//         usedGb: 0.0,
//         price: 28000.0,
//         status: LockerStatus.available,
//         passwordHash: '',
//         createdAt: now.subtract(const Duration(days: 2)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//       LockerModel(
//         id: '11',
//         number: 'I666II',
//         capacityGb: 20,
//         usedGb: 0.0,
//         price: 28000.0,
//         status: LockerStatus.available,
//         passwordHash: '',
//         createdAt: now.subtract(const Duration(days: 1)),
//         updatedAt: now,
//         region: 'UZ',
//       ),
//       LockerModel(
//         id: '12',
//         number: 'J888JJ',
//         capacityGb: 50,
//         usedGb: 0.0,
//         price: 65000.0,
//         status: LockerStatus.available,
//         isPremium: true,
//         passwordHash: '',
//         createdAt: now,
//         updatedAt: now,
//         region: 'UZ',
//       ),
//     ];
//   }
//
//   static List<FileModel> getFilesForLocker(String lockerId) {
//     final now = DateTime.now();
//
//     // Bo'sh lockerlar uchun
//     if (lockerId == '1' || lockerId == '2' || lockerId == '3' ||
//         lockerId == '6' || lockerId == '7' || lockerId == '8' ||
//         lockerId == '9' || lockerId == '10' || lockerId == '11' || lockerId == '12') {
//       return [];
//     }
//
//     // Active lockerlar uchun turli xil fayllar
//     if (lockerId == '4') {
//       return [
//         FileModel(
//           id: 'f1',
//           name: 'Passport_copy.pdf',
//           type: 'pdf',
//           size: 2458624, // ~2.4 MB
//           uploadedAt: now.subtract(const Duration(days: 10)),
//           lockerId: lockerId,
//           isEncrypted: true,
//         ),
//         FileModel(
//           id: 'f2',
//           name: 'Family_photo.jpg',
//           type: 'image',
//           size: 4567890, // ~4.3 MB
//           uploadedAt: now.subtract(const Duration(days: 8)),
//           lockerId: lockerId,
//         ),
//         FileModel(
//           id: 'f3',
//           name: 'Work_contract.docx',
//           type: 'document',
//           size: 856432, // ~836 KB
//           uploadedAt: now.subtract(const Duration(days: 5)),
//           lockerId: lockerId,
//           isEncrypted: true,
//         ),
//         FileModel(
//           id: 'f4',
//           name: 'Presentation.pptx',
//           type: 'document',
//           size: 12458624, // ~11.8 MB
//           uploadedAt: now.subtract(const Duration(days: 3)),
//           lockerId: lockerId,
//         ),
//         FileModel(
//           id: 'f5',
//           name: 'Birthday_video.mp4',
//           type: 'video',
//           size: 125896745, // ~120 MB
//           uploadedAt: now.subtract(const Duration(days: 2)),
//           lockerId: lockerId,
//         ),
//         FileModel(
//           id: 'f6',
//           name: 'Music_collection.zip',
//           type: 'zip',
//           size: 68745632, // ~65.5 MB
//           uploadedAt: now.subtract(const Duration(days: 1)),
//           lockerId: lockerId,
//           isEncrypted: true,
//         ),
//       ];
//     }
//
//     if (lockerId == '5') {
//       return [
//         FileModel(
//           id: 'f7',
//           name: 'Diplom.pdf',
//           type: 'pdf',
//           size: 3256874, // ~3.1 MB
//           uploadedAt: now.subtract(const Duration(days: 40)),
//           lockerId: lockerId,
//           isEncrypted: true,
//         ),
//         FileModel(
//           id: 'f8',
//           name: 'Project_2024.zip',
//           type: 'zip',
//           size: 245678900, // ~234 MB
//           uploadedAt: now.subtract(const Duration(days: 35)),
//           lockerId: lockerId,
//           isEncrypted: true,
//         ),
//         FileModel(
//           id: 'f9',
//           name: 'Certificate.jpg',
//           type: 'image',
//           size: 2345678, // ~2.2 MB
//           uploadedAt: now.subtract(const Duration(days: 30)),
//           lockerId: lockerId,
//         ),
//         FileModel(
//           id: 'f10',
//           name: 'Thesis_final.docx',
//           type: 'document',
//           size: 8756432, // ~8.3 MB
//           uploadedAt: now.subtract(const Duration(days: 20)),
//           lockerId: lockerId,
//           isEncrypted: true,
//         ),
//         FileModel(
//           id: 'f11',
//           name: 'Presentation_defense.pptx',
//           type: 'document',
//           size: 25678432, // ~24.4 MB
//           uploadedAt: now.subtract(const Duration(days: 15)),
//           lockerId: lockerId,
//         ),
//         FileModel(
//           id: 'f12',
//           name: 'Research_data.xlsx',
//           type: 'document',
//           size: 15678432, // ~14.9 MB
//           uploadedAt: now.subtract(const Duration(days: 10)),
//           lockerId: lockerId,
//           isEncrypted: true,
//         ),
//         FileModel(
//           id: 'f13',
//           name: 'Interview_video.mp4',
//           type: 'video',
//           size: 456789012, // ~435 MB
//           uploadedAt: now.subtract(const Duration(days: 5)),
//           lockerId: lockerId,
//         ),
//         FileModel(
//           id: 'f14',
//           name: 'Portfolio.pdf',
//           type: 'pdf',
//           size: 18756432, // ~17.8 MB
//           uploadedAt: now.subtract(const Duration(days: 3)),
//           lockerId: lockerId,
//         ),
//       ];
//     }
//
//     return [];
//   }
// }