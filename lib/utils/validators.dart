import 'package:flutter/material.dart';
import 'package:skybox/l10n/app_localizations.dart';

import '../models/locker_model.dart';
import '../ui/locker_access_modal.dart';
import '../ui/register_modal.dart';

class Validators {


  static String? validateFullName(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Full name is required';
    }
    if (value.trim().length < 3) {
      return 'Full name must be at least 3 characters';
    }
    return null;
  }

  static String? validatePhone(String? value) {
    if (value == null || value.isEmpty) {
      return 'Phone number is required';
    }
    // Uzbek phone format: +998XXXXXXXXX
    final regex = RegExp(r'^\+998[0-9]{9}$');
    if (!regex.hasMatch(value)) {
      return 'Invalid phone format. Use +998XXXXXXXXX';
    }
    return null;
  }

  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }
    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }
    return null;
  }

  static String? validateOccupation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please select an occupation';
    }
    return null;
  }

  static bool isPremiumCode(String code) {
    // Premium pattern: A777AA (letter-digits-letter, with repeating digits)
    final regex = RegExp(r'^[A-Z]\d{3}[A-Z]{2}$');
    if (!regex.hasMatch(code)) return false;

    // Check if middle digits are repeating (e.g., 777, 888)
    final digits = code.substring(1, 4);
    return digits[0] == digits[1] && digits[1] == digits[2];
  }
}

void handleLockerTap(BuildContext context, LockerModel locker) {
  if (locker.status == LockerStatus.available) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => RegisterModal(locker: locker),
    );
  }
  if (locker.status == LockerStatus.active) {
    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (context) => LockerAccessModal(locker: locker),
    );
  }
}
