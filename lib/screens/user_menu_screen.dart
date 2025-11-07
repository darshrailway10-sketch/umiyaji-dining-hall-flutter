import 'package:flutter/material.dart';
import 'dart:async';
import '../core/constants/app_colors.dart';
import '../core/helpers/toast_helper.dart';
import '../services/menu_service.dart';
import '../services/realtime_service.dart';

class UserMenuScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const UserMenuScreen({super.key, required this.userData});

  @override
  State<UserMenuScreen> createState() => _UserMenuScreenState();
}

class _UserMenuScreenState extends State<UserMenuScreen> {
  List<Map<String, dynamic>> breakfastItems = [];
  List<Map<String, dynamic>> lunchItems = [];
  List<Map<String, dynamic>> dinnerItems = [];
  bool isLoading = true;
  StreamSubscription? _menuUpdatesSubscription;

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
    _setupRealTimeUpdates();
  }
  
  void _setupRealTimeUpdates() {
    RealtimeService.initialize('user', widget.userData['phone'] ?? '');
    
    _menuUpdatesSubscription = RealtimeService.updates.listen((update) {
      if (update['type'] == 'menu_update') {
        final action = update['action'];
        final data = update['data'];
        
        if (action == 'add' || action == 'edit') {
          _updateMenuItem(data);
        } else if (action == 'delete') {
          _removeMenuItem(data['_id']);
        }
      }
    });
  }
  
  void _updateMenuItem(Map<String, dynamic> item) {
    setState(() {
      final category = item['category'];
      final itemId = item['_id'];
      
      List<Map<String, dynamic>> targetList;
      switch (category) {
        case 'breakfast':
          targetList = breakfastItems;
          break;
        case 'lunch':
          targetList = lunchItems;
          break;
        case 'dinner':
          targetList = dinnerItems;
          break;
        default:
          return;
      }
      
      final existingIndex = targetList.indexWhere((i) => i['_id'] == itemId);
      if (existingIndex != -1) {
        targetList[existingIndex] = item;
      } else {
        targetList.add(item);
      }
    });
  }
  
  void _removeMenuItem(String itemId) {
    setState(() {
      breakfastItems.removeWhere((item) => item['_id'] == itemId);
      lunchItems.removeWhere((item) => item['_id'] == itemId);
      dinnerItems.removeWhere((item) => item['_id'] == itemId);
    });
  }

  Future<void> _loadMenuItems() async {
    try {
      final ownerPhone = widget.userData['ownerPhone'] ?? '';
      final breakfast = await MenuService.getMenuItems(ownerPhone, category: 'breakfast');
      final lunch = await MenuService.getMenuItems(ownerPhone, category: 'lunch');
      final dinner = await MenuService.getMenuItems(ownerPhone, category: 'dinner');
      
      setState(() {
        breakfastItems = breakfast;
        lunchItems = lunch;
        dinnerItems = dinner;
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ToastHelper.showError(e.toString());
    }
  }

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  @override
  void dispose() {
    _menuUpdatesSubscription?.cancel();
    RealtimeService.dispose();
    super.dispose();
  }
  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          _buildHeader(context),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator(color: AppColors.primary))
                : RefreshIndicator(
                    onRefresh: _loadMenuItems,
                    child: CustomScrollView(
                      slivers: [
                        SliverPadding(
                          padding: const EdgeInsets.all(16),
                          sliver: SliverGrid(
                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 1,
                              childAspectRatio: 1.2,
                              mainAxisSpacing: 16,
                            ),
                            delegate: SliverChildListDelegate([
                              _buildCategoryCard('Breakfast', breakfastItems, Icons.wb_sunny, const Color(0xFFFF9800)),
                              _buildCategoryCard('Lunch', lunchItems, Icons.lunch_dining, const Color(0xFF4CAF50)),
                              _buildCategoryCard('Dinner', dinnerItems, Icons.dinner_dining, const Color(0xFF9C27B0)),
                            ]),
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(16, MediaQuery.of(context).padding.top + 10, 16, 20),
      decoration: const BoxDecoration(
        color: Color(0xFF6C63FF),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.restaurant_menu,
              color: Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Menu',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              Text(
                'Today\'s offerings',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.white70,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard(String title, List<Map<String, dynamic>> items, IconData icon, Color color) {
    return GestureDetector(
      onTap: () => _showCategoryItems(title, items),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.1),
              blurRadius: 20,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          children: [
            Positioned(
              top: -20,
              right: -20,
              child: Container(
                width: 100,
                height: 100,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(icon, color: color, size: 24),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          '${items.length} items',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    items.isEmpty ? 'No items available' : 'Tap to view items',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  if (items.isNotEmpty)
                    Column(
                      children: items.take(2).map((item) => Container(
                        margin: const EdgeInsets.only(bottom: 8),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _truncateText(item['name'], 60),
                                style: const TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '₹${item['price']}',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: color,
                              ),
                            ),
                          ],
                        ),
                      )).toList(),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoryItems(String title, List<Map<String, dynamic>> items) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.8,
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(20),
            topRight: Radius.circular(20),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? const Center(
                      child: Text(
                        'No items available',
                        style: TextStyle(
                          fontSize: 16,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 20),
                      itemCount: items.length,
                      itemBuilder: (context, index) => _buildMenuItem(items[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuItem(Map<String, dynamic> item) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _truncateText(item['name'], 60),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (item['description'] != null && item['description'].isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      item['description'],
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                Text(
                  '₹${item['price']}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}