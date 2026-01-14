  import 'dart:convert';
import 'dart:typed_data';
  import 'package:dio/dio.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';
  import '../constants/constants.dart';
import '../models/locker_model.dart';
  import '../models/file_model.dart';
  import 'package:encrypt/encrypt.dart' as encrypt;

  class SupabaseApiService {
    final SupabaseClient _client;
    final Dio _dio = Dio();
     SupabaseApiService(this._client);

    // Pagination constants
    static const int defaultPageSize = 20;
    static const int filesPageSize = 50;

    // ============================================
    // LOGGER METHODS
    // ============================================

    void _logInfo(String method, String message) {
      print('✅ [$method] $message');
    }

    void _logError(String method, String message, {dynamic error}) {
      print('❌ [$method] $message ${error != null ? 'Error: $error' : ''}');
    }

    void _logSuccess(String method, String message) {
      print('🎉 [$method] $message');
    }

    void _logWarning(String method, String message) {
      print('⚠️ [$method] $message');
    }

    // ============================================
    // LOCKERS WITH PAGINATION
    // ============================================
    // SupabaseApiService ichiga qo'shing:

    /// Search lockers with filters (premium/status)
    Future<PaginatedResponse<LockerModel>> searchLockersWithFilter({
      required String query,
      int page = 0,
      int pageSize = defaultPageSize,
      bool? isPremiumFilter,
      LockerStatus? statusFilter,
    }) async {
      const method = 'searchLockersWithFilter';
      try {
        _logInfo(
          method,
          'Searching: "$query", page: $page, premium: $isPremiumFilter, status: $statusFilter',
        );

        final from = page * pageSize;
        final to = from + pageSize - 1;

        // Build query
        var dataQuery = _client.from('lockers').select();

        // Search filter
        dataQuery = dataQuery.ilike('number', '%$query%');

        // Premium filter
        if (isPremiumFilter != null) {
          dataQuery = dataQuery.eq('is_premium', isPremiumFilter);
        }

        // Status filter
        if (statusFilter != null) {
          dataQuery = dataQuery.eq(
            'status',
            statusFilter.toString().split('.').last,
          );
        }

        // Execute with pagination
        final data = await dataQuery
            .order('number', ascending: true)
            .range(from, to);

        // Count query - same filters
        var countQuery = _client.from('lockers').select();
        countQuery = countQuery.ilike('number', '%$query%');

        if (isPremiumFilter != null) {
          countQuery = countQuery.eq('is_premium', isPremiumFilter);
        }
        if (statusFilter != null) {
          countQuery = countQuery.eq(
            'status',
            statusFilter.toString().split('.').last,
          );
        }

        final countResult = await countQuery;
        final totalCount = countResult.length;

        final lockers = (data as List)
            .map((json) => LockerModel.fromJson(json))
            .toList();

        final result = PaginatedResponse<LockerModel>(
          items: lockers,
          currentPage: page,
          pageSize: pageSize,
          totalCount: totalCount,
          totalPages: totalCount > 0 ? (totalCount / pageSize).ceil() : 0,
          hasNextPage: (page + 1) * pageSize < totalCount,
          hasPreviousPage: page > 0,
        );

        _logSuccess(method, 'Found ${lockers.length} results out of $totalCount');
        return result;
      } catch (e) {
        _logError(method, 'Search failed', error: e);
        rethrow;
      }
    }

    // Mavjud searchLockers metodini ham yangilang (backward compatibility uchun):
    Future<PaginatedResponse<LockerModel>> searchLockers({
      required String query,
      int page = 0,
      int pageSize = defaultPageSize,
    }) async {
      return searchLockersWithFilter(
        query: query,
        page: page,
        pageSize: pageSize,
      );
    }

    /// Get paginated lockers with count
    Future<PaginatedResponse<LockerModel>> getLockersPaginated({
      int page = 0,
      int pageSize = defaultPageSize,
      LockerStatus? statusFilter,
      bool? isPremiumFilter, // 🔹 true = premium, false = non-premium, null = all
      String? sortBy = 'number',
      bool ascending = true,
    }) async {
      const method = 'getLockersPaginated';
      try {
        _logInfo(method, 'Fetching page $page with pageSize $pageSize');

        final from = page * pageSize;
        final to = from + pageSize - 1;

        var query = _client.from('lockers').select();

        // ========================
        // Apply filters
        // ========================
        if (statusFilter != null) {
          query = query.eq('status', statusFilter.toString().split('.').last);
        }

        // 🔹 Premium filter qo‘shildi
        if (isPremiumFilter != null) {
          query = query.eq('is_premium', isPremiumFilter);
          // Supabase DB da 'is_premium' BOOLEAN tipida bo‘lishi kerak
        }

        // ========================
        // Sorting & Pagination
        // ========================
        final data = await query
            .order(sortBy ?? 'number', ascending: ascending)
            .range(from, to);

        // ========================
        // Count query
        // ========================
        var countQuery = _client.from('lockers').count();

        if (statusFilter != null) {
          countQuery = countQuery.eq(
            'status',
            statusFilter.toString().split('.').last,
          );
        }
        if (isPremiumFilter != null) {
          countQuery = countQuery.eq('is_premium', isPremiumFilter);
        }

        final totalCount = await countQuery;

        final lockers = (data as List)
            .map((json) => LockerModel.fromJson(json))
            .toList();

        final result = PaginatedResponse<LockerModel>(
          items: lockers,
          currentPage: page,
          pageSize: pageSize,
          totalCount: totalCount,
          totalPages: (totalCount / pageSize).ceil(),
          hasNextPage: (page + 1) * pageSize < totalCount,
          hasPreviousPage: page > 0,
        );

        _logSuccess(
          method,
          'Fetched ${lockers.length} items, total: $totalCount',
        );
        return result;
      } catch (e) {
        _logError(method, 'Failed to fetch paginated lockers', error: e);
        rethrow;
      }
    }

    /// Search lockers with pagination

    // ============================================
    // FILES WITH PAGINATION
    // ============================================

    /// Get paginated files for a locker
    Future<PaginatedResponse<FileModel>> getLockerFilesPaginated({
      required String lockerId,
      int page = 0,
      int pageSize = filesPageSize,
      String? fileTypeFilter,
    }) async {
      const method = 'getLockerFilesPaginated';
      try {
        _logInfo(method, 'Fetching files for locker: $lockerId, page: $page');

        final from = page * pageSize;
        final to = from + pageSize - 1;

        // Build data query
        var dataQuery = _client.from('files').select().eq('locker_id', lockerId);

        if (fileTypeFilter != null && fileTypeFilter.isNotEmpty) {
          dataQuery = dataQuery.eq('type', fileTypeFilter);
        }

        final data = await dataQuery
            .order('uploaded_at', ascending: false)
            .range(from, to);

        // Get count
        var countQuery = _client.from('files').count().eq('locker_id', lockerId);

        if (fileTypeFilter != null && fileTypeFilter.isNotEmpty) {
          countQuery = countQuery.eq('type', fileTypeFilter);
        }

        final totalCount = await countQuery;

        final files = (data as List)
            .map((json) => FileModel.fromJson(json))
            .toList();

        final result = PaginatedResponse<FileModel>(
          items: files,
          currentPage: page,
          pageSize: pageSize,
          totalCount: totalCount,
          totalPages: (totalCount / pageSize).ceil(),
          hasNextPage: (page + 1) * pageSize < totalCount,
          hasPreviousPage: page > 0,
        );

        _logSuccess(method, 'Fetched ${files.length} files, total: $totalCount');
        return result;
      } catch (e) {
        _logError(method, 'Failed to fetch paginated files', error: e);
        rethrow;
      }
    }

    // ============================================
    // RENTAL HISTORY WITH PAGINATION
    // ============================================

    /// Get paginated rental history
    Future<PaginatedResponse<Map<String, dynamic>>>
    getLockerRentalHistoryPaginated({
      required String lockerId,
      int page = 0,
      int pageSize = 20,
    }) async {
      const method = 'getLockerRentalHistoryPaginated';
      try {
        _logInfo(method, 'Fetching rental history: page $page');

        final from = page * pageSize;
        final to = from + pageSize - 1;

        // Get data
        final data = await _client
            .from('rental_history')
            .select()
            .eq('locker_id', lockerId)
            .order('created_at', ascending: false)
            .range(from, to);

        // Get count
        final totalCount = await _client
            .from('rental_history')
            .count()
            .eq('locker_id', lockerId);

        final history = List<Map<String, dynamic>>.from(data as List);

        final result = PaginatedResponse<Map<String, dynamic>>(
          items: history,
          currentPage: page,
          pageSize: pageSize,
          totalCount: totalCount,
          totalPages: (totalCount / pageSize).ceil(),
          hasNextPage: (page + 1) * pageSize < totalCount,
          hasPreviousPage: page > 0,
        );

        _logSuccess(method, 'Fetched ${history.length} records');
        return result;
      } catch (e) {
        _logError(method, 'Failed to fetch rental history', error: e);
        rethrow;
      }
    }

    // ============================================
    // LEGACY METHODS (backward compatibility)
    // ============================================

    // Future<List<LockerModel>> getAllLockers() async {
    //   const method = 'getAllLockers';
    //   try {
    //     _logInfo(method, 'Fetching all lockers...');
    //
    //     final response = await _client
    //         .from('lockers')
    //         .select()
    //         .order('number', ascending: true);
    //
    //     _logSuccess(method, 'Successfully fetched ${response.length} lockers');
    //     return (response as List)
    //         .map((json) => LockerModel.fromJson(json))
    //         .toList();
    //   } catch (e) {
    //     _logError(method, 'Failed to fetch lockers', error: e);
    //     rethrow;
    //   }
    // }

    Future<LockerModel> getLockerById(String lockerId) async {
      const method = 'getLockerById';
      try {
        _logInfo(method, 'Fetching locker by ID: $lockerId');

        final response = await _client
            .from('lockers')
            .select()
            .eq('id', lockerId)
            .single();

        _logSuccess(method, 'Successfully fetched locker: ${response['number']}');
        return LockerModel.fromJson(response);
      } catch (e) {
        _logError(method, 'Failed to fetch locker by ID: $lockerId', error: e);
        rethrow;
      }
    }

    Future<LockerModel?> getLockerByNumber(String lockerNumber) async {
      const method = 'getLockerByNumber';
      try {
        _logInfo(method, 'Fetching locker by number: $lockerNumber');

        final response = await _client
            .from('lockers')
            .select()
            .eq('number', lockerNumber)
            .maybeSingle();

        if (response == null) {
          _logWarning(method, 'Locker not found: $lockerNumber');
          return null;
        }

        _logSuccess(method, 'Successfully fetched locker: ${response['number']}');
        return LockerModel.fromJson(response);
      } catch (e) {
        _logError(
          method,
          'Failed to fetch locker by number: $lockerNumber',
          error: e,
        );
        rethrow;
      }
    }

    Future<Map<String, dynamic>> rentLocker({
      required String lockerId,
      required String fullName,
      required String phoneNumber,
      required String profession,
      required int rentalMonths,
      required String password,
      required int capacityGb,
    }) async {
      const method = 'rentLocker';
      try {
        _logInfo(method, '''
        Renting locker:
        - Locker ID: $lockerId
        - Name: $fullName
        - Phone: $phoneNumber
        - Profession: $profession
        - Months: $rentalMonths
        - Capacity: ${capacityGb}GB
        ''');

        final response = await _client.rpc(
          'rent_locker',
          params: {
            'locker_id_param': lockerId,
            'full_name_param': fullName,
            'phone_number_param': phoneNumber,
            'profession_param': profession,
            'rental_months_param': rentalMonths,
            'password_param': password,
            'capacity_gb_param': capacityGb,
          },
        );

        _logSuccess(method, 'Locker rented successfully: $lockerId');
        return Map<String, dynamic>.from(response);
      } catch (e) {
        _logError(method, 'Failed to rent locker: $lockerId', error: e);
        rethrow;
      }
    }

    /// Verify locker password via Edge Function (IP-based blocking)
    Future<Map<String, dynamic>> verifyLockerPassword(
        String lockerId,
        String password,
        ) async {
      const method = 'verifyLockerPassword';
      try {
        _logInfo(method, 'Verifying password for locker: $lockerId');

        // Edge Function URL
        final functionUrl = Uri.parse(
          '${Constants.supabaseUrl}/functions/v1/smooth-responder',
        );


        final response = await _dio.post(
          functionUrl.toString(),
          data: {
            'locker_id': lockerId,
            'password': password,
          },
          options: Options(
            headers: {
              'Authorization': 'Bearer ${_client.auth.currentSession?.accessToken ?? ''}',
              'Content-Type': 'application/json',
            },
            validateStatus: (status) => status! < 500, // Don't throw on 4xx
          ),
        );

        final result = response.data as Map<String, dynamic>;

        // Log natijani
        if (result['success'] == true) {
          _logSuccess(method, 'Password verified successfully');
        } else if (result['locked'] == true) {
          _logWarning(method, 'IP blocked: ${result['message']}');
        } else {
          _logWarning(method, 'Wrong password: ${result['attempts_left']} attempts left');
        }

        return result;
      } on DioException catch (e) {
        _logError(method, 'Network error', error: e.message);

        // Network xatoligini user-friendly qilish
        if (e.type == DioExceptionType.connectionTimeout) {
          return {
            'success': false,
            'error': 'Internet aloqasi yo\'q. Qaytadan urinib ko\'ring.',
          };
        } else if (e.type == DioExceptionType.receiveTimeout) {
          return {
            'success': false,
            'error': 'Server javob bermadi. Qaytadan urinib ko\'ring.',
          };
        }

        return {
          'success': false,
          'error': 'Xatolik yuz berdi: ${e.message}',
        };
      } catch (e) {
        _logError(method, 'Unexpected error', error: e);
        return {
          'success': false,
          'error': 'Kutilmagan xatolik: ${e.toString()}',
        };
      }
    }


    Future<Map<String, int>> getLockerStatistics() async {
      const method = 'getLockerStatistics';
      try {
        _logInfo(method, 'Fetching locker statistics...');

        final response = await _client.rpc('get_locker_statistics');
        final stats = Map<String, int>.from(response as Map);

        _logSuccess(method, 'Statistics fetched: $stats');
        return stats;
      } catch (e) {
        _logError(method, 'Failed to fetch locker statistics', error: e);
        rethrow;
      }
    }

    // ============================================
    // FILES (No Pagination)
    // ============================================

    Future<List<FileModel>> getLockerFiles(String lockerId) async {
      const method = 'getLockerFiles';
      try {
        _logInfo(method, 'Fetching files for locker: $lockerId');

        final response = await _client
            .from('files')
            .select()
            .eq('locker_id', lockerId)
            .order('uploaded_at', ascending: false);

        _logSuccess(
          method,
          'Successfully fetched ${response.length} files for locker: $lockerId',
        );
        return (response as List)
            .map((json) => FileModel.fromJson(json))
            .toList();
      } catch (e) {
        _logError(
          method,
          'Failed to fetch files for locker: $lockerId',
          error: e,
        );
        rethrow;
      }
    }

    Future<FileModel> uploadFile({
      required String lockerId,
      required String fileName,
      required String fileType,
      required int fileSize,
      required Uint8List fileBytes,
    }) async {
      const method = 'uploadFile';
      try {
        _logInfo(method, '''
      Uploading file:
      - Locker ID: $lockerId
      - File: $fileName
      - Type: $fileType
      - Size: ${fileSize / 1024 / 1024} MB
      ''');

        // 1️⃣ Faylni shifrlash
        final key = encrypt.Key.fromUtf8('32charslongsecretkey!!!!!!!!!!!!');
        final iv = encrypt.IV.fromLength(16);
        final encrypter = encrypt.Encrypter(encrypt.AES(key));
        final encryptedBytes = encrypter.encryptBytes(fileBytes, iv: iv).bytes;

        final timestamp = DateTime.now().millisecondsSinceEpoch;
        final extension = fileName.split('.').last;
        final storagePath = '$lockerId/$timestamp.$extension';

        // 2️⃣ Shifrlangan faylni storage ga upload qilish
        await _client.storage
            .from('locker-files')
            .uploadBinary(storagePath, encryptedBytes);

        _logSuccess(method, 'File uploaded to storage successfully');

        // 3️⃣ DB ga insert qilish, is_encrypted = true
        final response = await _client
            .from('files')
            .insert({
              'name': fileName,
              'type': fileType,
              'size': fileSize,
              'extension': extension,
              'locker_id': lockerId,
              'file_path': storagePath,
              'storage_bucket': 'locker-files',
              'is_encrypted': true,
              'uploaded_at': DateTime.now().toUtc(),
            })
            .select()
            .single();

        _logSuccess(method, 'File record inserted successfully: $fileName');
        return FileModel.fromJson(response);
      } catch (e) {
        _logError(method, 'Failed to upload file: $fileName', error: e);
        rethrow;
      }
    }



    Future<Uint8List> downloadFile(String filePath) async {
      const method = 'downloadFile';
      try {
        _logInfo(method, 'Downloading file: $filePath');

        final bytes = await _client.storage
            .from('locker-files')
            .download(filePath);

        _logSuccess(
          method,
          'File downloaded successfully: ${bytes.length} bytes',
        );
        return bytes;
      } catch (e) {
        _logError(method, 'Failed to download file: $filePath', error: e);
        rethrow;
      }
    }

    String getFileUrl(String filePath) {
      const method = 'getFileUrl';
      try {
        _logInfo(method, 'Getting file URL for: $filePath');

        final url = _client.storage.from('locker-files').getPublicUrl(filePath);

        _logSuccess(method, 'File URL generated: $url');
        return url;
      } catch (e) {
        _logError(method, 'Failed to get file URL: $filePath', error: e);
        rethrow;
      }
    }

    Future<double> getAvailableStorage(String lockerId) async {
      const method = 'getAvailableStorage';
      try {
        _logInfo(method, 'Checking available storage for locker: $lockerId');

        final locker = await getLockerById(lockerId);
        final available = locker.capacityGb - locker.usedGb;

        _logSuccess(
          method,
          'Available storage: ${available.toStringAsFixed(2)} GB',
        );
        return available;
      } catch (e) {
        _logError(
          method,
          'Failed to get available storage for locker: $lockerId',
          error: e,
        );
        rethrow;
      }
    }

    // ============================================
    // RENTAL HISTORY (No Pagination)
    // ============================================

    Future<List<Map<String, dynamic>>> getLockerRentalHistory(
      String lockerId,
    ) async {
      const method = 'getLockerRentalHistory';
      try {
        _logInfo(method, 'Fetching rental history for locker: $lockerId');

        final response = await _client
            .from('rental_history')
            .select()
            .eq('locker_id', lockerId)
            .order('created_at', ascending: false);

        _logSuccess(
          method,
          'Successfully fetched ${response.length} rental records',
        );
        return List<Map<String, dynamic>>.from(response as List);
      } catch (e) {
        _logError(
          method,
          'Failed to fetch rental history for locker: $lockerId',
          error: e,
        );
        rethrow;
      }
    }

    // ============================================
    // REALTIME SUBSCRIPTIONS
    // ============================================

    RealtimeChannel subscribeToLocker(
      String lockerId,
      void Function(PostgresChangePayload) callback,
    ) {
      const method = 'subscribeToLocker';
      try {
        _logInfo(method, 'Subscribing to locker changes: $lockerId');

        final channel = _client
            .channel('locker:$lockerId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'lockers',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'id',
                value: lockerId,
              ),
              callback: callback,
            )
            .subscribe();

        _logSuccess(method, 'Subscribed to locker changes: $lockerId');
        return channel;
      } catch (e) {
        _logError(method, 'Failed to subscribe to locker: $lockerId', error: e);
        rethrow;
      }
    }

    RealtimeChannel subscribeToFiles(
      String lockerId,
      void Function(PostgresChangePayload) callback,
    ) {
      const method = 'subscribeToFiles';
      try {
        _logInfo(method, 'Subscribing to files changes: $lockerId');

        final channel = _client
            .channel('files:$lockerId')
            .onPostgresChanges(
              event: PostgresChangeEvent.all,
              schema: 'public',
              table: 'files',
              filter: PostgresChangeFilter(
                type: PostgresChangeFilterType.eq,
                column: 'locker_id',
                value: lockerId,
              ),
              callback: callback,
            )
            .subscribe();

        _logSuccess(method, 'Subscribed to files changes: $lockerId');
        return channel;
      } catch (e) {
        _logError(method, 'Failed to subscribe to files: $lockerId', error: e);
        rethrow;
      }
    }

    Future<void> unsubscribeFromChannel(RealtimeChannel channel) async {
      const method = 'unsubscribeFromChannel';
      try {
        _logInfo(method, 'Unsubscribing from channel: ${channel.topic}');

        await _client.removeChannel(channel);

        _logSuccess(method, 'Unsubscribed from channel: ${channel.topic}');
      } catch (e) {
        _logError(
          method,
          'Failed to unsubscribe from channel: ${channel.topic}',
          error: e,
        );
        rethrow;
      }
    }

    // ============================================
    // UTILITY METHODS
    // ============================================

    Future<bool> isLockerAvailable(String lockerNumber) async {
      const method = 'isLockerAvailable';
      try {
        _logInfo(method, 'Checking locker availability: $lockerNumber');

        final locker = await getLockerByNumber(lockerNumber);
        final isAvailable =
            locker != null && locker.status == LockerStatus.available;

        return isAvailable;
      } catch (e) {
        _logError(
          method,
          'Failed to check locker availability: $lockerNumber',
          error: e,
        );
        rethrow;
      }
    }

    Future<String> getSignedFileUrl(String path) async {
      final res = await _client.storage
          .from('locker-files')
          .createSignedUrl(path, 300); // 300 = 5 daqiqa

      return res;
    }

    Future<LockerModel> getLockerByNumberWithValidation(
      String lockerNumber,
    ) async {
      const method = 'getLockerByNumberWithValidation';
      try {
        _logInfo(method, 'Validating locker: $lockerNumber');

        final locker = await getLockerByNumber(lockerNumber);
        if (locker == null) {
          _logError(method, 'Locker not found: $lockerNumber');
          throw Exception('Locker not found: $lockerNumber');
        }

        _logSuccess(method, 'Locker validated: ${locker.number}');
        return locker;
      } catch (e) {
        _logError(method, 'Locker validation failed: $lockerNumber', error: e);
        rethrow;
      }
    }

    Future<void> updateLockerStorage({
      required String lockerId,
      required int newCapacityGb,
    }) async {
      const method = 'updateLockerStorage';
      try {
        _logInfo(method, 'Updating storage: $lockerId -> ${newCapacityGb}GB');

        await _client.from('lockers').update({
          'capacity_gb': newCapacityGb,
          'updated_at': DateTime.now().toUtc().toIso8601String(),
        }).eq('id', lockerId);

        _logSuccess(method, 'Storage updated successfully');
      } catch (e) {
        _logError(method, 'Failed to update storage', error: e);
        rethrow;
      }
    }// supabase_api_service.dart ichida payment metodlari

    /// Click to'lovni boshlash
    Future<Map<String, dynamic>> initiateClickPayment({
      required String lockerId,
      required double amount,
      required String phoneNumber,
      required String fullName,
      String? promoCode,
    }) async {
      try {
        final orderId = DateTime.now().millisecondsSinceEpoch.toString();

        print('🟢 CLICK PAYMENT INITIATION');
        print('   Amount: $amount so\'m');
        print('   Order ID: $orderId');

        // 1️⃣ Database ga transaction yaratish
        final response = await _client.from('payment_transactions').insert({
          'order_id': orderId,
          'locker_id': lockerId,
          'provider': 'click',  // ← Provider: click
          'amount': amount,
          'status': 'pending',
          'phone_number': phoneNumber,
          'full_name': fullName,
          'promo_code': promoCode,
          'original_amount': amount,
          'discount_amount': promoCode != null ? 0 : null,
          'created_at': DateTime.now().toIso8601String(),
        }).select().single();

        // 2️⃣ Click URL yaratish
        const String merchantId = '51057';
        const String serviceId = '88660';
        const String returnUrl = 'myapp://payment-result'; // Deep link

        final clickUrl = Uri.parse('https://my.click.uz/services/pay').replace(
          queryParameters: {
            'service_id': serviceId,
            'merchant_id': merchantId,
            'amount': amount.toStringAsFixed(2),  // So'm formatida
            'transaction_param': orderId,
            'return_url': returnUrl,
          },
        );

        // 3️⃣ URL ni bazaga saqlash
        await _client
            .from('payment_transactions')
            .update({'payment_url': clickUrl.toString()})
            .eq('id', response['id']);

        print('✅ Click payment URL created');
        print('   URL: ${clickUrl.toString()}');

        return {
          'success': true,
          'order_id': orderId,
          'payment_url': clickUrl.toString(),
          'transaction_id': response['id'],
          'provider': 'click',
        };
      } catch (e) {
        print('❌ Click payment error: $e');
        return {
          'success': false,
          'error': e.toString(),
        };
      }
    }

    /// Payme to'lovni boshlash
    Future<Map<String, dynamic>> initiatePaymePayment({
      required String lockerId,
      required double amount,
      required String phoneNumber,
      required String fullName,
      String? promoCode,
    }) async {
      try {
        final orderId = DateTime.now().millisecondsSinceEpoch.toString();

        print('🔵 PAYME PAYMENT INITIATION');
        print('   Amount: $amount so\'m');
        print('   Order ID: $orderId');

        // 1️⃣ Database ga transaction yaratish
        final response = await _client.from('payment_transactions').insert({
          'order_id': orderId,
          'locker_id': lockerId,
          'provider': 'payme',  // ← Provider: payme
          'amount': amount,
          'status': 'pending',
          'phone_number': phoneNumber,
          'full_name': fullName,
          'promo_code': promoCode,
          'original_amount': amount,
          'discount_amount': promoCode != null ? 0 : null,
          'created_at': DateTime.now().toIso8601String(),
        }).select().single();

        // 2️⃣ Payme URL yaratish
        const String merchantId = 'YOUR_PAYME_MERCHANT_ID'; // TODO: O'zgartirish kerak

        // Amount tiyinga aylantirish (Payme tiyin bilan ishlaydi)
        final amountInTiyin = (amount * 100).toInt();

        // Account parametri (Payme dokumentatsiyasi bo'yicha)
        final accountParams = {
          'order_id': orderId,
        };
        final accountJson = jsonEncode(accountParams);
        final accountBase64 = base64Encode(utf8.encode(accountJson));

        final paymeUrl = Uri.parse('https://checkout.paycom.uz').replace(
          pathSegments: [merchantId],
          queryParameters: {
            'amount': amountInTiyin.toString(),  // Tiyin formatida
            'account': accountBase64,
          },
        );

        // 3️⃣ URL ni bazaga saqlash
        await _client
            .from('payment_transactions')
            .update({'payment_url': paymeUrl.toString()})
            .eq('id', response['id']);

        print('✅ Payme payment URL created');
        print('   URL: ${paymeUrl.toString()}');

        return {
          'success': true,
          'order_id': orderId,
          'payment_url': paymeUrl.toString(),
          'transaction_id': response['id'],
          'provider': 'payme',
        };
      } catch (e) {
        print('❌ Payme payment error: $e');
        return {
          'success': false,
          'error': e.toString(),
        };
      }
    }

    /// Universal to'lov boshlash (provider bo'yicha)
    Future<Map<String, dynamic>> initiatePayment({
      required String provider, // 'click' yoki 'payme'
      required String lockerId,
      required double amount,
      required String phoneNumber,
      required String fullName,
      String? promoCode,
    }) async {
      print('💳 INITIATING PAYMENT');
      print('   Provider: $provider');
      print('   Amount: $amount so\'m');

      if (provider == 'click') {
        return await initiateClickPayment(
          lockerId: lockerId,
          amount: amount,
          phoneNumber: phoneNumber,
          fullName: fullName,
          promoCode: promoCode,
        );
      } else if (provider == 'payme') {
        return await initiatePaymePayment(
          lockerId: lockerId,
          amount: amount,
          phoneNumber: phoneNumber,
          fullName: fullName,
          promoCode: promoCode,
        );
      } else {
        return {
          'success': false,
          'error': 'Noto\'g\'ri to\'lov usuli: $provider',
        };
      }
    }

    /// To'lov URL'ni ochish (universal)
    Future<void> openPaymentUrl(String paymentUrl) async {
      try {
        final Uri url = Uri.parse(paymentUrl);

        if (await canLaunchUrl(url)) {
          await launchUrl(
            url,
            mode: LaunchMode.externalApplication,
          );
          print('✅ Payment URL opened: $paymentUrl');
        } else {
          throw 'Could not launch $paymentUrl';
        }
      } catch (e) {
        print('❌ Failed to open payment URL: $e');
        rethrow;
      }
    }

    /// To'lov statusini tekshirish (universal)
    Future<Map<String, dynamic>> checkPaymentStatus(String orderId) async {
      try {
        print('🔍 Checking payment status: $orderId');

        final response = await _client
            .from('payment_transactions')
            .select('*')
            .eq('order_id', orderId)
            .single();

        final status = response['status'] as String;
        final provider = response['provider'] as String;

        print('📊 Status: $status (Provider: $provider)');

        return {
          'success': true,
          'status': status,
          'provider': provider,
          'transaction': response,
        };
      } catch (e) {
        print('❌ Status check failed: $e');
        return {
          'success': false,
          'error': e.toString(),
        };
      }
    }

    Future<void> deleteFile(
        String fileId,
        String filePath, {
          Function(double)? onProgress,
        }) async {
      const method = 'deleteFile';
      try {
        _logInfo(method, 'Deleting file: $fileId, path: $filePath');

        // 1. Delete from storage (70% progress)
        onProgress?.call(0.1);
        await _deleteFromStorage(filePath, onProgress: (progress) {
          onProgress?.call(0.1 + (progress * 0.6));
        });

        _logSuccess(method, 'File deleted from storage');

        // 2. Delete from database (30% progress)
        onProgress?.call(0.7);
        await _client.from('files').delete().eq('id', fileId);
        onProgress?.call(1.0);

        _logSuccess(method, 'File deleted from database');
        _logSuccess(method, 'File completely deleted: $fileId');
      } catch (e) {
        _logError(method, 'Failed to delete file: $fileId', error: e);
        throw Exception('Fayl o\'chirishda xatolik: $e');
      }
    }

    /// Delete from storage with progress
    Future<void> _deleteFromStorage(
        String filePath, {
          Function(double)? onProgress,
        }) async {
      try {
        onProgress?.call(0.0);

        // Supabase storage delete doesn't support progress,
        // but we can simulate it for UX
        await _client.storage.from('locker-files').remove([filePath]);

        onProgress?.call(1.0);
      } catch (e) {
        print('❌ Storage delete error: $e');
        rethrow;
      }
    }

    // Click to'lov sahifasini ochish
    Future<void> openClickPayment(String paymentUrl) async {
      final Uri url = Uri.parse(paymentUrl);
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        throw 'Could not launch $paymentUrl';
      }
    }

  }



  // ============================================
  // PAGINATION RESPONSE MODEL
  // ============================================

  class PaginatedResponse<T> {
    final List<T> items;
    final int currentPage;
    final int pageSize;
    final int totalCount;
    final int totalPages;
    final bool hasNextPage;
    final bool hasPreviousPage;

    PaginatedResponse({
      required this.items,
      required this.currentPage,
      required this.pageSize,
      required this.totalCount,
      required this.totalPages,
      required this.hasNextPage,
      required this.hasPreviousPage,
    });

    bool get isEmpty => items.isEmpty;

    bool get isNotEmpty => items.isNotEmpty;

    int get itemCount => items.length;
  }
