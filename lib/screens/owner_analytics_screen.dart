import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../core/constants/app_colors.dart';
import '../core/helpers/toast_helper.dart';
import '../services/order_service.dart';

class OwnerAnalyticsScreen extends StatefulWidget {
  const OwnerAnalyticsScreen({super.key});

  @override
  State<OwnerAnalyticsScreen> createState() => _OwnerAnalyticsScreenState();
}

class _OwnerAnalyticsScreenState extends State<OwnerAnalyticsScreen> {
  Map<String, dynamic>? analyticsData;
  bool isLoading = true;
  String selectedPeriod = 'today';

  final List<Map<String, String>> periods = [
    {'value': 'today', 'label': 'Today'},
    {'value': 'yesterday', 'label': 'Yesterday'},
    {'value': 'week', 'label': 'Week'},
    {'value': 'month', 'label': 'Month'},
  ];

  @override
  void initState() {
    super.initState();
    _loadAnalytics();
  }

  Future<void> _loadAnalytics() async {
    setState(() => isLoading = true);
    try {
      final response = await OrderService.getComprehensiveAnalytics(period: selectedPeriod);
      setState(() {
        analyticsData = response?['data'] ?? response;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ToastHelper.showError('Failed to load analytics');
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      body: CustomScrollView(
        physics: const BouncingScrollPhysics(),
        slivers: [
          _buildHeader(w),
          SliverToBoxAdapter(child: SizedBox(height: w * 0.02)),
          _buildPeriodSelector(w),
          if (isLoading)
            SliverFillRemaining(
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            )
          else if (analyticsData != null)
            ..._buildContent(w),
        ],
      ),
    );
  }

  Widget _buildHeader(double w) {
    return SliverAppBar(
      expandedHeight: w * 0.25,
      floating: false,
      pinned: true,
      automaticallyImplyLeading: false,
      backgroundColor: AppColors.primary,
      flexibleSpace: FlexibleSpaceBar(
        centerTitle: false,
        titlePadding: EdgeInsets.only(left: w * 0.04, bottom: w * 0.04),
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.analytics_outlined, color: Colors.white, size: w * 0.05),
            SizedBox(width: w * 0.02),
            Text(
              'Business Insights',
              style: TextStyle(
                color: Colors.white,
                fontSize: w * 0.04,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        background: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                AppColors.primary,
                AppColors.primary.withOpacity(0.8),
                AppColors.accent,
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPeriodSelector(double w) {
    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.all(w * 0.03),
        padding: EdgeInsets.all(w * 0.01),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(w * 0.03),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: periods.map((period) {
            final isSelected = selectedPeriod == period['value'];
            return Expanded(
              child: GestureDetector(
                onTap: () {
                  setState(() => selectedPeriod = period['value']!);
                  _loadAnalytics();
                },
                child: Container(
                  margin: EdgeInsets.all(w * 0.01),
                  padding: EdgeInsets.symmetric(vertical: w * 0.03),
                  decoration: BoxDecoration(
                    color: isSelected ? AppColors.primary : Colors.transparent,
                    borderRadius: BorderRadius.circular(w * 0.02),
                  ),
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        period['label']!,
                        style: TextStyle(
                          color: isSelected ? Colors.white : AppColors.textSecondary,
                          fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                          fontSize: w * 0.032,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  List<Widget> _buildContent(double w) {
    final summary = analyticsData!['summary'];
    final menu = analyticsData!['menu'];
    final engagement = analyticsData!['engagement'];
    final attendance = analyticsData!['attendance'];

    return [
      SliverToBoxAdapter(child: SizedBox(height: w * 0.03)),
      _buildSummaryCards(w, summary),
      SliverToBoxAdapter(child: SizedBox(height: w * 0.03)),
      _buildAttendanceCard(w, attendance),
      SliverToBoxAdapter(child: SizedBox(height: w * 0.03)),
      _buildTopItems(w, menu),
      SliverToBoxAdapter(child: SizedBox(height: w * 0.03)),
      _buildTopUsers(w, engagement),
      SliverToBoxAdapter(child: SizedBox(height: w * 0.05)),
    ];
  }

  Widget _buildSummaryCards(double w, Map<String, dynamic> summary) {
    final cards = [
      {'icon': Icons.currency_rupee, 'label': 'Revenue', 'value': '₹${summary['totalRevenue']}', 'color': Colors.green},
      {'icon': Icons.shopping_bag, 'label': 'Orders', 'value': '${summary['totalOrders']}', 'color': Colors.blue},
      {'icon': Icons.people, 'label': 'Users', 'value': '${summary['activeUsers']}', 'color': Colors.orange},
      {'icon': Icons.trending_up, 'label': 'Avg Order', 'value': '₹${summary['averageOrderValue']}', 'color': Colors.purple},
    ];

    return SliverPadding(
      padding: EdgeInsets.symmetric(horizontal: w * 0.03),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 1.4,
          crossAxisSpacing: w * 0.03,
          mainAxisSpacing: w * 0.03,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final card = cards[index];
            return Container(
              padding: EdgeInsets.all(w * 0.03),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(w * 0.03),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(card['icon'] as IconData, color: card['color'] as Color, size: w * 0.08),
                  SizedBox(height: w * 0.02),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      card['value'] as String,
                      style: TextStyle(
                        fontSize: w * 0.045,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  SizedBox(height: w * 0.01),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      card['label'] as String,
                      style: TextStyle(
                        fontSize: w * 0.03,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
          childCount: cards.length,
        ),
      ),
    );
  }

  Widget _buildAttendanceCard(double w, Map<String, dynamic> attendance) {
    final comingCount = (attendance['comingToEat'] as List).length;
    final notComingCount = (attendance['notComingToEat'] as List).length;
    final rate = attendance['attendanceRate'] ?? 0;

    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: w * 0.03),
        padding: EdgeInsets.all(w * 0.04),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(w * 0.03),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.people_alt, color: AppColors.primary, size: w * 0.06),
                SizedBox(width: w * 0.02),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Attendance',
                      style: TextStyle(
                        fontSize: w * 0.045,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: w * 0.03, vertical: w * 0.01),
                  decoration: BoxDecoration(
                    color: AppColors.success.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(w * 0.02),
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      '$rate%',
                      style: TextStyle(
                        fontSize: w * 0.03,
                        fontWeight: FontWeight.bold,
                        color: AppColors.success,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: w * 0.04),
            Row(
              children: [
                Expanded(
                  child: _buildAttendanceItem(w, 'Coming', comingCount, Colors.green),
                ),
                SizedBox(width: w * 0.03),
                Expanded(
                  child: _buildAttendanceItem(w, 'Not Coming', notComingCount, Colors.orange),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAttendanceItem(double w, String label, int count, Color color) {
    return Container(
      padding: EdgeInsets.all(w * 0.03),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(w * 0.02),
      ),
      child: Column(
        children: [
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '$count',
              style: TextStyle(
                fontSize: w * 0.06,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ),
          SizedBox(height: w * 0.01),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              label,
              style: TextStyle(
                fontSize: w * 0.03,
                color: AppColors.textSecondary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopItems(double w, Map<String, dynamic> menu) {
    final topItems = (menu['topItems'] ?? []) as List;
    if (topItems.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: w * 0.03),
        padding: EdgeInsets.all(w * 0.04),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(w * 0.03),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.restaurant_menu, color: AppColors.primary, size: w * 0.06),
                SizedBox(width: w * 0.02),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Top Items',
                      style: TextStyle(
                        fontSize: w * 0.045,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: w * 0.03),
            ...topItems.take(5).map((item) => _buildTopItemRow(w, item)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopItemRow(double w, Map<String, dynamic> item) {
    return Container(
      margin: EdgeInsets.only(bottom: w * 0.02),
      padding: EdgeInsets.all(w * 0.03),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(w * 0.02),
      ),
      child: Row(
        children: [
          Container(
            width: w * 0.08,
            height: w * 0.08,
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${item['count']}',
                  style: TextStyle(
                    fontSize: w * 0.03,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(width: w * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item['name'] ?? '',
                  style: TextStyle(
                    fontSize: w * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  item['category'] ?? '',
                  style: TextStyle(
                    fontSize: w * 0.028,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '₹${item['revenue']}',
              style: TextStyle(
                fontSize: w * 0.035,
                fontWeight: FontWeight.bold,
                color: AppColors.success,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTopUsers(double w, Map<String, dynamic> engagement) {
    final topUsers = (engagement['mostActiveUsers'] ?? []) as List;
    if (topUsers.isEmpty) return const SliverToBoxAdapter(child: SizedBox.shrink());

    return SliverToBoxAdapter(
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: w * 0.03),
        padding: EdgeInsets.all(w * 0.04),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(w * 0.03),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.star, color: AppColors.primary, size: w * 0.06),
                SizedBox(width: w * 0.02),
                Expanded(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      'Top Users',
                      style: TextStyle(
                        fontSize: w * 0.045,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: w * 0.03),
            ...topUsers.take(5).map((user) => _buildTopUserRow(w, user)).toList(),
          ],
        ),
      ),
    );
  }

  Widget _buildTopUserRow(double w, Map<String, dynamic> user) {
    final name = user['name'] ?? '';
    final phone = user['phone'] ?? '';
    final orderCount = user['orderCount'] ?? 0;

    return Container(
      margin: EdgeInsets.only(bottom: w * 0.02),
      padding: EdgeInsets.all(w * 0.03),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(w * 0.02),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: w * 0.05,
            backgroundColor: AppColors.primary,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                name.isNotEmpty ? name[0].toUpperCase() : '?',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: w * 0.04,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          SizedBox(width: w * 0.03),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: TextStyle(
                    fontSize: w * 0.035,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  phone,
                  style: TextStyle(
                    fontSize: w * 0.028,
                    color: AppColors.textSecondary,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: w * 0.03, vertical: w * 0.01),
            decoration: BoxDecoration(
              color: AppColors.success.withOpacity(0.1),
              borderRadius: BorderRadius.circular(w * 0.02),
            ),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                '$orderCount orders',
                style: TextStyle(
                  fontSize: w * 0.028,
                  fontWeight: FontWeight.bold,
                  color: AppColors.success,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
