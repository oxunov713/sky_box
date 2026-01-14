import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../constants/constants.dart';
import '../models/locker_model.dart';
import '../cubits/locker_cubit.dart';
import '../cubits/register_cubit.dart';
import '../services/payment_repository.dart';

class RegisterModal extends StatefulWidget {
  final LockerModel locker;

  const RegisterModal({Key? key, required this.locker}) : super(key: key);

  @override
  State<RegisterModal> createState() => _RegisterModalState();
}

class _RegisterModalState extends State<RegisterModal> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _promoCodeController = TextEditingController();

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  @override
  void initState() {
    super.initState();
    context.read<RegisterCubit>().selectProfession(Constants.professions.first);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _promoCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<RegisterCubit, RegisterState>(
      listener: (context, state) async {
        if (state is RegisterSuccess) {
          Navigator.pop(context);
          _showSnackBar(context, state.message, true);
          context.go('/locker/${state.lockerId}');
          context.read<LockerCubit>().loadLocker(state.lockerId);
        } else if (state is RegisterError) {
          _showSnackBar(context, state.message, false);
        } else if (state is RegisterCancelled) {
          _showSnackBar(context, 'To\'lov bekor qilindi', false);
        }
      },
      child: Dialog(
        backgroundColor: Colors.transparent,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 480),
          decoration: BoxDecoration(
            color: const Color(0xFF0A0E1A),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      children: [
                        _buildLockerCard(),
                        const SizedBox(height: 24),
                        _buildInput(
                          controller: _nameController,
                          label: 'To\'liq ism',
                          icon: Icons.person,
                          validator: (v) =>
                              v!.isEmpty ? 'Ismingizni kiriting' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildInput(
                          controller: _phoneController,
                          label: 'Telefon',
                          icon: Icons.phone,
                          formatters: [PhoneFormatter()],
                          keyboardType: TextInputType.phone,
                          validator: (v) =>
                              (v?.replaceAll(RegExp(r'[^\d]'), '').length ??
                                      0) <
                                  12
                              ? 'To\'liq raqam kiriting'
                              : null,
                        ),
                        const SizedBox(height: 16),
                        _buildProfessionDropdown(),
                        const SizedBox(height: 16),
                        _buildPasswordInput(
                          controller: _passwordController,
                          label: 'Parol',
                          visible: _passwordVisible,
                          onToggle: () => setState(
                            () => _passwordVisible = !_passwordVisible,
                          ),
                          validator: (v) =>
                              v!.length < 4 ? 'Kamida 6 ta belgi' : null,
                        ),
                        const SizedBox(height: 16),
                        _buildPasswordInput(
                          controller: _confirmPasswordController,
                          label: 'Parolni tasdiqlang',
                          visible: _confirmPasswordVisible,
                          onToggle: () => setState(
                            () => _confirmPasswordVisible =
                                !_confirmPasswordVisible,
                          ),
                          validator: (v) => v != _passwordController.text
                              ? 'Parollar mos emas'
                              : null,
                        ),
                        const SizedBox(height: 24),
                        _buildPromoSection(),
                        const SizedBox(height: 24),
                        _buildPaymentSection(),
                        const SizedBox(height: 24),
                        _buildPriceCard(),
                        const SizedBox(height: 24),
                        _buildPaymentStatusWidget(),
                        const SizedBox(height: 16),
                        _buildSubmitButton(),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1A1F35), width: 1)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: const Color(0xFF5E72E4),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.shopping_bag,
              color: Colors.white,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Javon sotib olish',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                SizedBox(height: 2),
                Text(
                  'Ma\'lumotlarni to\'ldiring',
                  style: TextStyle(color: Color(0xFF8B92B0), fontSize: 13),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.close, color: Color(0xFF8B92B0)),
          ),
        ],
      ),
    );
  }

  Widget _buildLockerCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: widget.locker.isPremium
              ? [
                  const Color(0xFFFFD700).withOpacity(0.15),
                  const Color(0xFFFFD700).withOpacity(0.05),
                ]
              : [
                  const Color(0xFF5E72E4).withOpacity(0.15),
                  const Color(0xFF5E72E4).withOpacity(0.05),
                ],
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: widget.locker.isPremium
              ? const Color(0xFFFFD700)
              : const Color(0xFF5E72E4),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.locker.number.toUpperCase(),
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.w900,
                    color: widget.locker.isPremium
                        ? const Color(0xFFFFD700)
                        : const Color(0xFF5E72E4),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    if (widget.locker.isPremium)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFFD700).withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: const Text(
                          'PREMIUM',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFFFD700),
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                    if (widget.locker.isPremium) const SizedBox(width: 8),
                    Text(
                      '${widget.locker.capacityGb} GB xotira',
                      style: const TextStyle(
                        fontSize: 14,
                        color: Color(0xFF8B92B0),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              color: widget.locker.isPremium
                  ? const Color(0xFFFFD700)
                  : const Color(0xFF5E72E4),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.cloud, color: Colors.white, size: 24),
          ),
        ],
      ),
    );
  }

  Widget _buildInput({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    List<TextInputFormatter>? formatters,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      inputFormatters: formatters,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: const Color(0xFF5E72E4), size: 20),
        labelStyle: const TextStyle(color: Color(0xFF8B92B0)),
        filled: true,
        fillColor: const Color(0xFF141829),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF5E72E4), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF5252), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildPasswordInput({
    required TextEditingController controller,
    required String label,
    required bool visible,
    required VoidCallback onToggle,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: !visible,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: const Icon(Icons.lock, color: Color(0xFF5E72E4), size: 20),
        suffixIcon: IconButton(
          onPressed: onToggle,
          icon: Icon(
            visible ? Icons.visibility_off : Icons.visibility,
            color: const Color(0xFF8B92B0),
            size: 20,
          ),
        ),
        labelStyle: const TextStyle(color: Color(0xFF8B92B0)),
        filled: true,
        fillColor: const Color(0xFF141829),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF5E72E4), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF5252), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
      ),
    );
  }

  Widget _buildProfessionDropdown() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final cubit = context.read<RegisterCubit>();
        return DropdownButtonFormField<String>(
          value: cubit.selectedProfession,
          items: Constants.professions
              .map(
                (p) => DropdownMenuItem(
                  value: p,
                  child: Text(p, style: const TextStyle(color: Colors.white)),
                ),
              )
              .toList(),
          onChanged: (v) => cubit.selectProfession(v!),
          style: const TextStyle(color: Colors.white, fontSize: 15),
          dropdownColor: const Color(0xFF141829),
          icon: const Icon(Icons.arrow_drop_down, color: Color(0xFF5E72E4)),
          decoration: InputDecoration(
            labelText: 'Kasb',
            prefixIcon: const Icon(
              Icons.work,
              color: Color(0xFF5E72E4),
              size: 20,
            ),
            labelStyle: const TextStyle(color: Color(0xFF8B92B0)),
            filled: true,
            fillColor: const Color(0xFF141829),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(
                color: Color(0xFF5E72E4),
                width: 1.5,
              ),
            ),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
          ),
        );
      },
    );
  }

  Widget _buildPromoSection() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final cubit = context.read<RegisterCubit>();
        final isValidating = state is RegisterValidatingPromo;

        return Column(
          children: [
            TextFormField(
              controller: _promoCodeController,
              textCapitalization: TextCapitalization.characters,
              enabled: !isValidating,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
              decoration: InputDecoration(
                labelText: 'Promo kod (ixtiyoriy)',
                hintText: 'FREE2024',
                prefixIcon: const Icon(
                  Icons.local_offer,
                  color: Color(0xFF5E72E4),
                  size: 20,
                ),
                suffixIcon: isValidating
                    ? const Padding(
                        padding: EdgeInsets.all(12),
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Color(0xFF5E72E4),
                          ),
                        ),
                      )
                    : (_promoCodeController.text.isNotEmpty
                          ? IconButton(
                              onPressed: () {
                                _promoCodeController.clear();
                                cubit.clearPromoCode();
                              },
                              icon: const Icon(
                                Icons.close,
                                size: 18,
                                color: Color(0xFF8B92B0),
                              ),
                            )
                          : null),
                labelStyle: const TextStyle(color: Color(0xFF8B92B0)),
                hintStyle: const TextStyle(color: Color(0xFF8B92B0)),
                filled: true,
                fillColor: const Color(0xFF141829),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(
                    color: Color(0xFF5E72E4),
                    width: 1.5,
                  ),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              onChanged: (v) {
                if (v.length >= 4) {
                  cubit.validatePromoCode(v, widget.locker.price);
                } else {
                  cubit.clearPromoCode();
                }
              },
            ),

            if (state is RegisterPromoValidated) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFF00D9A3).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF00D9A3)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.check_circle,
                      color: Color(0xFF00D9A3),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.isFree
                            ? "🎉 100% chegirma - BEPUL!"
                            : '✨ Promo kod qo\'llanildi',
                        style: const TextStyle(
                          color: Color(0xFF00D9A3),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],

            if (state is RegisterPromoInvalid &&
                state.errorMessage != null) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFF5252).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFF5252)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Color(0xFFFF5252),
                      size: 20,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        state.errorMessage!,
                        style: const TextStyle(
                          color: Color(0xFFFF5252),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }

  Widget _buildPaymentSection() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final cubit = context.read<RegisterCubit>();

        // Agar promo 100% bo'lsa — to'lov usuli ko'rsatilmaydi
        if (cubit.hasValidPromo && cubit.discountedPrice == 0) {
          return const SizedBox.shrink();
        }

        final isProcessing =
            state is RegisterPaymentProcessing || state is RegisterPaymentPolling;

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'To‘lov usuli',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 12),

            Row(
              children: [
                Expanded(
                  child: _buildPaymentCard(
                    label: 'Payme',
                    iconAsset: 'assets/payme_logo.png',
                    isSelected: cubit.selectedPaymentProvider == PaymentProvider.payme,
                    isEnabled: !isProcessing,
                    onTap: !isProcessing
                        ? () => cubit.selectPaymentProvider(PaymentProvider.payme)
                        : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildPaymentCard(
                    label: 'Click',
                    iconAsset: 'assets/click_logo.png',
                    isSelected: cubit.selectedPaymentProvider == PaymentProvider.click,
                    isEnabled: !isProcessing,
                    onTap: !isProcessing
                        ? () => cubit.selectPaymentProvider(PaymentProvider.click)
                        : null,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildPaymentCard({
    required String label,
    required String iconAsset,
    required bool isSelected,
    required bool isEnabled,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: isEnabled ? onTap : null,
      child: Opacity(
        opacity: isEnabled ? 1.0 : 0.4,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: 100,
              height: 100,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withOpacity(0.15)    // Active state
                    : Colors.white.withOpacity(0.06),   // Inactive state
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: isSelected
                      ? Colors.white
                      : Colors.white.withOpacity(0.12),
                  width: isSelected ? 2 : 1,
                ),
                boxShadow: isSelected
                    ? [
                  BoxShadow(
                    color: Colors.white.withOpacity(0.25),
                    blurRadius: 15,
                    spreadRadius: 1,
                  ),
                ]
                    : [],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.asset(iconAsset, fit: BoxFit.contain),
              ),
            ),

            const SizedBox(height: 10),

            Text(
              label,
              style: TextStyle(
                color: isSelected ? Colors.white : Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }




  Widget _buildPriceCard() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final cubit = context.read<RegisterCubit>();
        final price = cubit.discountedPrice ?? widget.locker.price;
        final hasDiscount =
            cubit.discountedPrice != null &&
            cubit.discountedPrice! < widget.locker.price;
        final isFree = cubit.hasValidPromo && cubit.discountedPrice == 0;

        if (isFree) return const SizedBox.shrink();

        return Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF5E72E4), Color(0xFF3FECF6)],
            ),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Jami to\'lov',
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                    const SizedBox(height: 4),
                    if (hasDiscount) ...[
                      Text(
                        '${_formatPrice(widget.locker.price)} so\'m',
                        style: const TextStyle(
                          color: Colors.white60,
                          fontSize: 14,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                      const SizedBox(height: 2),
                    ],
                    Text(
                      '${_formatPrice(price)} so\'m',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.payment, color: Colors.white, size: 32),
            ],
          ),
        );
      },
    );
  }

  Widget _buildPaymentStatusWidget() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        if (state is RegisterPaymentPolling) {
          return Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF5E72E4).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF5E72E4)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Color(0xFF5E72E4),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _getStatusMessage(state.currentStatus),
                        style: const TextStyle(
                          color: Color(0xFF5E72E4),
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  'To\'lovni amalga oshiring va sahifaga qayting',
                  style: TextStyle(color: Color(0xFF8B92B0), fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }

  Widget _buildSubmitButton() {
    return BlocBuilder<RegisterCubit, RegisterState>(
      builder: (context, state) {
        final cubit = context.read<RegisterCubit>();
        final isLoading = state is RegisterLoading;
        final isProcessing =
            state is RegisterPaymentProcessing ||
            state is RegisterPaymentPolling;
        final isFree = cubit.hasValidPromo && cubit.discountedPrice == 0;

        if (isProcessing) {
          // Cancel button
          return SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: () => cubit.cancelPayment(),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFFF5252),
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 0,
              ),
              child: const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.close, size: 20),
                  SizedBox(width: 8),
                  Text(
                    'To\'lovni bekor qilish',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          );
        }

        return SizedBox(
          width: double.infinity,
          height: 50,
          child: ElevatedButton(
            onPressed: isLoading ? null : () => _handleSubmit(cubit),
            style: ElevatedButton.styleFrom(
              backgroundColor: isFree
                  ? const Color(0xFF00D9A3)
                  : const Color(0xFF5E72E4),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              elevation: 0,
            ),
            child: isLoading
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        isFree ? Icons.check_circle : Icons.payment,
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        isFree ? 'Javonni olish' : 'To\'lovga o\'tish',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
          ),
        );
      },
    );
  }

  void _handleSubmit(RegisterCubit cubit) {
    if (!_formKey.currentState!.validate()) return;

    cubit.submitRegistration(
      locker: widget.locker,
      fullName: _nameController.text.trim(),
      phoneNumber: _phoneController.text,
      profession: cubit.selectedProfession!,
      password: _passwordController.text,
      promoCode: _promoCodeController.text.isNotEmpty
          ? _promoCodeController.text
          : null,
    );
  }

  void _showSnackBar(BuildContext context, String message, bool isSuccess) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle : Icons.error,
              color: Colors.white,
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: isSuccess
            ? const Color(0xFF00D9A3)
            : const Color(0xFFFF5252),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  String _formatPrice(double price) {
    return NumberFormat('#,###', 'uz_UZ').format(price).replaceAll(',', ' ');
  }

  String _getStatusMessage(PaymentStatus status) {
    switch (status) {
      case PaymentStatus.pending:
        return 'To\'lov kutilmoqda...';
      case PaymentStatus.processing:
        return 'To\'lov qayta ishlanmoqda...';
      case PaymentStatus.completed:
        return 'To\'lov muvaffaqiyatli!';
      case PaymentStatus.failed:
        return 'To\'lov muvaffaqiyatsiz';
      case PaymentStatus.cancelled:
        return 'To\'lov bekor qilindi';
    }
  }
}

class PhoneFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue old,
    TextEditingValue newValue,
  ) {
    final digits = newValue.text.replaceAll(RegExp(r'[^\d]'), '');
    if (digits.isEmpty) return newValue.copyWith(text: '');

    String formatted = '+998 ';
    if (digits.length > 3) {
      formatted += digits.substring(3, digits.length > 5 ? 5 : digits.length);
    }
    if (digits.length > 5) {
      formatted +=
          ' ${digits.substring(5, digits.length > 8 ? 8 : digits.length)}';
    }
    if (digits.length > 8) {
      formatted +=
          ' ${digits.substring(8, digits.length > 10 ? 10 : digits.length)}';
    }
    if (digits.length > 10) {
      formatted +=
          ' ${digits.substring(10, digits.length > 12 ? 12 : digits.length)}';
    }

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }
}
