import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/helpers/toast_helper.dart';
import '../services/menu_service.dart';

class MenuManagementPage extends StatefulWidget {
  final String ownerPhone;

  const MenuManagementPage({super.key, required this.ownerPhone});

  @override
  State<MenuManagementPage> createState() => _MenuManagementPageState();
}

class _MenuManagementPageState extends State<MenuManagementPage> {
  List<Map<String, dynamic>> breakfastItems = [];
  List<Map<String, dynamic>> lunchItems = [];
  List<Map<String, dynamic>> dinnerItems = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
  }

  String _truncateText(String text, int maxLength) {
    if (text.length <= maxLength) return text;
    return '${text.substring(0, maxLength)}...';
  }

  Future<void> _loadMenuItems() async {
    try {
      final allItems = await MenuService.getMenuItems(widget.ownerPhone);
      
      setState(() {
        breakfastItems = allItems.where((item) => item['category'] == 'breakfast').toList();
        lunchItems = allItems.where((item) => item['category'] == 'lunch').toList();
        dinnerItems = allItems.where((item) => item['category'] == 'dinner').toList();
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ToastHelper.showError(e.toString());
    }
  }

  @override
  Widget build(BuildContext context) {
    final w = MediaQuery.of(context).size.width;
    if (isLoading) {
      return const Center(child: CircularProgressIndicator(color: AppColors.primary));
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(
            child: Container(
              padding: EdgeInsets.all(w * 0.04),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    AppColors.primary.withOpacity(0.1),
                    AppColors.accent.withOpacity(0.05),
                  ],
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: EdgeInsets.all(w * 0.02),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(w * 0.02),
                    ),
                    child: Icon(
                      Icons.restaurant_menu,
                      color: AppColors.primary,
                      size: w * 0.045,
                    ),
                  ),
                  SizedBox(width: w * 0.03),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Menu Manager',
                        style: TextStyle(
                          fontSize: w * 0.04,
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      Text(
                        'Manage your dining offerings',
                        style: TextStyle(
                          fontSize: w * 0.028,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: EdgeInsets.all(w * 0.04),
            sliver: SliverGrid(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 1,
                childAspectRatio: 1.2,
                mainAxisSpacing: w * 0.04,
              ),
              delegate: SliverChildListDelegate([
                _buildCategoryCard('Breakfast', breakfastItems, 'breakfast', Icons.wb_sunny, const Color(0xFFFF9800)),
                _buildCategoryCard('Lunch', lunchItems, 'lunch', Icons.lunch_dining, const Color(0xFF4CAF50)),
                _buildCategoryCard('Dinner', dinnerItems, 'dinner', Icons.dinner_dining, const Color(0xFF9C27B0)),
              ]),
            ),
          ),
        ],
      ),
      floatingActionButton: Container(
        decoration: BoxDecoration(
          gradient: AppColors.primaryGradient,
          borderRadius: BorderRadius.circular(w * 0.04),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 12,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: FloatingActionButton(
          onPressed: _showAddItemDialog,
          backgroundColor: Colors.transparent,
          elevation: 0,
          child: Icon(Icons.add, color: Colors.white, size: w * 0.055),
        ),
      ),
    );
  }

  Widget _buildCategoryCard(String title, List<Map<String, dynamic>> items, String category, IconData icon, Color color) {
    final w = MediaQuery.of(context).size.width;
    return GestureDetector(
      onTap: () => _showCategoryItems(title, items, category),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(w * 0.04),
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
              top: -w * 0.05,
              right: -w * 0.05,
              child: Container(
                width: w * 0.25,
                height: w * 0.25,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.all(w * 0.05),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: EdgeInsets.all(w * 0.025),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(w * 0.02),
                        ),
                        child: Icon(icon, color: color, size: w * 0.05),
                      ),
                      const Spacer(),
                      Container(
                        padding: EdgeInsets.symmetric(horizontal: w * 0.025, vertical: w * 0.012),
                        decoration: BoxDecoration(
                          color: color.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(w * 0.04),
                        ),
                        child: Text(
                          '${items.length} items',
                          style: TextStyle(
                            color: color,
                            fontWeight: FontWeight.w600,
                            fontSize: w * 0.028,
                          ),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: w * 0.04),
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: w * 0.05,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  SizedBox(height: w * 0.015),
                  Text(
                    items.isEmpty ? 'No items added yet' : 'Tap to manage items',
                    style: TextStyle(
                      fontSize: w * 0.03,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const Spacer(),
                  if (items.isNotEmpty)
                    Column(
                      children: items.take(2).map((item) => Container(
                        margin: EdgeInsets.only(bottom: w * 0.015),
                        padding: EdgeInsets.all(w * 0.025),
                        decoration: BoxDecoration(
                          color: AppColors.background,
                          borderRadius: BorderRadius.circular(w * 0.015),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                _truncateText(item['name'], 60),
                                style: TextStyle(
                                  fontSize: w * 0.03,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            Text(
                              '₹${item['price']}',
                              style: TextStyle(
                                fontSize: w * 0.03,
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

  Widget _buildMenuItem(Map<String, dynamic> item) {
    final w = MediaQuery.of(context).size.width;
    return Container(
      margin: EdgeInsets.only(bottom: w * 0.03),
      padding: EdgeInsets.all(w * 0.04),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(w * 0.03),
        border: Border.all(color: AppColors.divider),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                   item['name'],
                  style: TextStyle(
                    fontSize: w * 0.04,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimary,
                  ),
                ),
                if (item['description'] != null && item['description'].isNotEmpty)
                  Padding(
                    padding: EdgeInsets.only(top: w * 0.01),
                    child: Text(
                      item['description'],
                      style: TextStyle(
                        fontSize: w * 0.035,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                SizedBox(height: w * 0.02),
                Text(
                  '₹${item['price']}',
                  style: TextStyle(
                    fontSize: w * 0.04,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ],
            ),
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              IconButton(
                onPressed: () => _showEditItemDialog(item),
                icon: Icon(Icons.edit, color: AppColors.primary, size: w * 0.05),
              ),
              IconButton(
                onPressed: () => _deleteItem(item['_id']),
                icon: Icon(Icons.delete, color: AppColors.error, size: w * 0.05),
              ),
            ],
          ),
        ],
      ),
    );
  }

  void _showAddItemDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    final minutesController = TextEditingController();
    String selectedCategory = 'breakfast';

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: const Text('Add Menu Item'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              DropdownButtonFormField<String>(
                value: selectedCategory,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  DropdownMenuItem(value: 'breakfast', child: Text('Breakfast')),
                  DropdownMenuItem(value: 'lunch', child: Text('Lunch')),
                  DropdownMenuItem(value: 'dinner', child: Text('Dinner')),
                ],
                onChanged: (value) => setState(() => selectedCategory = value!),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: nameController,
                decoration: const InputDecoration(labelText: 'Item Name'),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: priceController,
                decoration: const InputDecoration(labelText: 'Price'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: minutesController,
                decoration: const InputDecoration(labelText: 'Minutes to prepare'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => _addItem(
                nameController.text,
                priceController.text,
                minutesController.text,
                selectedCategory,
              ),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditItemDialog(Map<String, dynamic> item) {
    final nameController = TextEditingController(text: item['name']);
    final priceController = TextEditingController(text: item['price'].toString());
    final minutesController = TextEditingController(text: item['minutes']?.toString() ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Item'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Item Name'),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(labelText: 'Price'),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: minutesController,
              decoration: const InputDecoration(labelText: 'Minutes to prepare'),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _updateItem(
              item['_id'],
              nameController.text,
              priceController.text,
              minutesController.text,
            ),
            child: const Text('Update'),
          ),
        ],
      ),
    );
  }

  Future<void> _addItem(String name, String price, String minutes, String category) async {
    if (name.isEmpty || price.isEmpty || minutes.isEmpty) {
      ToastHelper.showError('All fields are required');
      return;
    }

    try {
      await MenuService.createMenuItem(
        name: name,
        price: double.parse(price),
        category: category,
        ownerPhone: widget.ownerPhone,
        description: '${minutes} min',
      );
      
      Navigator.pop(context);
      ToastHelper.showSuccess('Item added successfully');
      _loadMenuItems();
    } catch (e) {
      ToastHelper.showError(e.toString());
    }
  }

  Future<void> _updateItem(String id, String name, String price, String minutes) async {
    if (name.isEmpty || price.isEmpty || minutes.isEmpty) {
      ToastHelper.showError('All fields are required');
      return;
    }

    try {
      await MenuService.updateMenuItem(
        id: id,
        name: name,
        price: double.parse(price),
        description: '${minutes} min',
      );
      
      Navigator.pop(context);
      Navigator.pop(context); // Close bottom sheet
      ToastHelper.showSuccess('Item updated successfully');
      _loadMenuItems();
    } catch (e) {
      ToastHelper.showError(e.toString());
    }
  }

  Future<void> _deleteItem(String id) async {
    try {
      await MenuService.deleteMenuItem(id);
      Navigator.pop(context); // Close bottom sheet
      ToastHelper.showSuccess('Item deleted successfully');
      _loadMenuItems();
    } catch (e) {
      ToastHelper.showError(e.toString());
    }
  }

  void _showCategoryItems(String title, List<Map<String, dynamic>> items, String category) {
    final w = MediaQuery.of(context).size.width;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.5,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(w * 0.05),
            topRight: Radius.circular(w * 0.05),
          ),
        ),
        child: Column(
          children: [
            Container(
              padding: EdgeInsets.all(w * 0.05),
              child: Row(
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: w * 0.05,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close, size: w * 0.06),
                  ),
                ],
              ),
            ),
            Expanded(
              child: items.isEmpty
                  ? Center(
                      child: Text(
                        'No items added yet',
                        style: TextStyle(
                          fontSize: w * 0.04,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: EdgeInsets.symmetric(horizontal: w * 0.05),
                      itemCount: items.length,
                      itemBuilder: (context, index) => _buildMenuItem(items[index]),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

extension StringCapitalize on String {
  String capitalize() {
    return "${this[0].toUpperCase()}${substring(1)}";
  }
}