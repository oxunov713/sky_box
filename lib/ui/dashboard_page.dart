// // ui/dashboard_page.dart
// import 'package:flutter/material.dart';
// import 'package:flutter_bloc/flutter_bloc.dart';
// import '../models/locker_model.dart';
// import '../utils/app_colors.dart';
// import '../cubits/locker_list_cubit.dart';
//
// class DashboardPage extends StatefulWidget {
//   const DashboardPage({Key? key}) : super(key: key);
//
//   @override
//   State<DashboardPage> createState() => _DashboardPageState();
// }
//
// class _DashboardPageState extends State<DashboardPage> {
//   @override
//   void initState() {
//     super.initState();
//     // Cubit orqali ma'lumotlarni yuklash
//     context.read<LockerListCubit>().loadAllLockers();
//   }
//
//   Map<String, dynamic> _calculateLockerStatus(List<LockerModel> lockers) {
//     int available = 0, reserved = 0, active = 0, archived = 0;
//
//     for (var locker in lockers) {
//       switch (locker.status) {
//         case LockerStatus.available:
//           available++;
//           break;
//         case LockerStatus.reserved:
//           reserved++;
//           break;
//         case LockerStatus.active:
//           active++;
//           break;
//         case LockerStatus.archived:
//           archived++;
//           break;
//       }
//     }
//
//     final total = available + reserved + active + archived;
//     final utilizationRate = total > 0
//         ? (((active + reserved) / total) * 100).round()
//         : 0;
//
//     return {
//       'available': available,
//       'reserved': reserved,
//       'active': active,
//       'archived': archived,
//       'total': total,
//       'utilization_rate': utilizationRate,
//     };
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final theme = Theme.of(context);
//     final size = MediaQuery.of(context).size;
//     final isMobile = size.width < 600;
//
//     return SafeArea(
//       child: Scaffold(
//         backgroundColor: AppColors.background,
//         body: BlocBuilder<LockerListCubit, LockerListState>(
//           builder: (context, state) {
//             return SingleChildScrollView(
//               padding: EdgeInsets.all(isMobile ? 16 : 24),
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   _buildHeader(theme, isMobile),
//                   const SizedBox(height: 24),
//
//                   // State ga qarab widget larni ko'rsatish
//                   _buildContent(theme, isMobile, state),
//                 ],
//               ),
//             );
//           },
//         ),
//       ),
//     );
//   }
//
//   Widget _buildContent(ThemeData theme, bool isMobile, LockerListState state) {
//     if (state is LockerListInitial || state is LockerListLoading) {
//       return const Center(child: CircularProgressIndicator());
//     }
//
//     if (state is LockerListError) {
//       return Center(
//         child: Column(
//           children: [
//             Icon(Icons.error_outline_rounded, size: 64, color: AppColors.error),
//             const SizedBox(height: 16),
//             Text(
//               state.message,
//               style: TextStyle(color: AppColors.textMuted, fontSize: 16),
//               textAlign: TextAlign.center,
//             ),
//             const SizedBox(height: 16),
//             ElevatedButton(
//               onPressed: () {
//                 context.read<LockerListCubit>().refresh();
//               },
//               child: Text('Qayta urinish'),
//             ),
//           ],
//         ),
//       );
//     }
//
//     if (state is LockerListLoaded) {
//       final status = _calculateLockerStatus(state.lockers);
//
//       return _buildStatsGrid(theme, isMobile, status, state.statistics);
//     }
//
//     return const SizedBox.shrink();
//   }
//
//   // ==================== UI WIDGETS ====================
//
//   Widget _buildHeader(ThemeData theme, bool isMobile) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Expanded(
//               child: Column(
//                 crossAxisAlignment: CrossAxisAlignment.start,
//                 children: [
//                   Text(
//                     'Statistika Paneli',
//                     style: theme.textTheme.headlineMedium?.copyWith(
//                       fontSize: isMobile ? 24 : 28,
//                       fontWeight: FontWeight.w700,
//                       color: AppColors.textPrimary,
//                     ),
//                   ),
//                   const SizedBox(height: 8),
//                   Text(
//                     'Javonlar soni, bandlik darajasi va tizim faoliyati haqidagi ma’lumotlar',
//                     style: theme.textTheme.bodyLarge?.copyWith(
//                       color: AppColors.textMuted,
//                       fontSize: isMobile ? 14 : 16,
//                     ),
//                   ),
//                 ],
//               ),
//             ),
//
//           ],
//         ),
//       ],
//     );
//   }
//
//   Widget _buildStatsGrid(
//     ThemeData theme,
//     bool isMobile,
//     Map<String, dynamic> status,
//     Map<String, int> statistics,
//   ) {
//     final totalLockers = status['total'] as int;
//     final utilizationRate = status['utilization_rate'] as int;
//
//     return GridView.count(
//       crossAxisCount: isMobile ? 2 : 4,
//       crossAxisSpacing: isMobile ? 12 : 16,
//       mainAxisSpacing: isMobile ? 12 : 16,
//       shrinkWrap: true,
//       physics: const NeverScrollableScrollPhysics(),
//       childAspectRatio: isMobile ? 1.2 : 1.1,
//       children: [
//         _buildStatCard(
//           theme: theme,
//           title: 'Jami javonlar',
//           value: statistics['total']?.toString() ?? '0',
//           icon: Icons.inventory_2_rounded,
//           color: AppColors.accent,
//           gradient: AppColors.accentGradient,
//         ),
//         _buildStatCard(
//           theme: theme,
//           title: 'Bo\'sh',
//           value: statistics['available']?.toString() ?? '0',
//           icon: Icons.check_circle_rounded,
//           color: AppColors.success,
//           gradient: LinearGradient(
//             colors: [AppColors.success, AppColors.success.withOpacity(0.7)],
//           ),
//         ),
//         _buildStatCard(
//           theme: theme,
//           title: 'Band',
//           value: statistics['active']?.toString() ?? '0',
//           icon: Icons.lock_rounded,
//           color: AppColors.occupied,
//           gradient: LinearGradient(
//             colors: [AppColors.occupied, AppColors.occupied.withOpacity(0.7)],
//           ),
//         ),
//         _buildStatCard(
//           theme: theme,
//           title: 'Foydalanish',
//           value: '$utilizationRate%',
//           icon: Icons.trending_up_rounded,
//           color: AppColors.cyan,
//           gradient: AppColors.cyanGradient,
//         ),
//       ],
//     );
//   }
//
//   Widget _buildStatCard({
//     required ThemeData theme,
//     required String title,
//     required String value,
//     required IconData icon,
//     required Color color,
//     required Gradient gradient,
//   }) {
//     return Container(
//       decoration: BoxDecoration(
//         gradient: LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [color.withOpacity(0.1), color.withOpacity(0.05)],
//         ),
//         borderRadius: BorderRadius.circular(16),
//         border: Border.all(color: color.withOpacity(0.2), width: 1),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.black.withOpacity(0.05),
//             blurRadius: 10,
//             offset: const Offset(0, 4),
//           ),
//         ],
//       ),
//       child: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             Container(
//               padding: const EdgeInsets.all(8),
//               decoration: BoxDecoration(
//                 gradient: gradient,
//                 borderRadius: BorderRadius.circular(10),
//               ),
//               child: Icon(icon, color: Colors.white, size: 20),
//             ),
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   value,
//                   style: theme.textTheme.headlineMedium?.copyWith(
//                     fontSize: 24,
//                     fontWeight: FontWeight.w700,
//                     color: color,
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   title,
//                   style: theme.textTheme.bodyMedium?.copyWith(
//                     color: AppColors.textMuted,
//                     fontSize: 13,
//                   ),
//                 ),
//               ],
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }
