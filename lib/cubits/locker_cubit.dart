
import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/locker_model.dart';
import '../services/supabase_api_service.dart';

abstract class LockerState {}

class LockerInitial extends LockerState {}

class LockerLoading extends LockerState {}

class LockerLoaded extends LockerState {
  final LockerModel locker;
  LockerLoaded(this.locker);
}

class LockerError extends LockerState {
  final String message;
  LockerError(this.message);
}

class LockerCubit extends Cubit<LockerState> {
  final SupabaseApiService _apiService;

  LockerCubit(this._apiService) : super(LockerInitial());

  Future<void> loadLocker(String lockerId) async {
    try {
      emit(LockerLoading());
      final locker = await _apiService.getLockerById(lockerId);
      emit(LockerLoaded(locker));
    } catch (e) {
      emit(LockerError('Javonni yuklashda xatolik: ${e.toString()}'));
    }
  }

  Future<void> refresh(String lockerId) async {
    await loadLocker(lockerId);
  }
}