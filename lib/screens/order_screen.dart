import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';
import '../core/helpers/toast_helper.dart';
import '../services/menu_service.dart';
import '../services/order_service.dart';

class OrderScreen extends StatefulWidget {
  final Map<String, dynamic> userData;

  const OrderScreen({super.key, required this.userData});

  @override
  State<OrderScreen> createState() => _OrderScreenState();
}

class _OrderScreenState extends State<OrderScreen> {
  List<Map<String, dynamic>> menuItems = [];
  Map<String, dynamic>? selectedItem;
  final TextEditingController _messageController = TextEditingController();
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
    _messageController.text = "I'll come to eat today";
  }

  Future<void> _loadMenuItems() async {
    try {
      final ownerPhone = widget.userData['ownerPhone'] ?? '';
      if (ownerPhone.isNotEmpty) {
        final items = await MenuService.getMenuItems(ownerPhone);
        setState(() {
          menuItems = items;
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() => isLoading = false);
      ToastHelper.showError('Failed to load menu');
    }
  }

  Future<void> _submitOrder() async {
    if (selectedItem == null) {
      ToastHelper.showError('Please select a menu item');
      return;
    }
    
    if (_messageController.text.trim().isEmpty) {
      ToastHelper.showError('Please enter a message');
      return;
    }

    try {
      final success = await OrderService.createOrder(
        menuItem: selectedItem!,
        message: _messageController.text.trim(),
      );
      
      if (success) {
        ToastHelper.showSuccess('Order submitted successfully!');
        Navigator.pop(context);
      } else {
        ToastHelper.showError('Failed to submit order');
      }
    } catch (e) {
      ToastHelper.showError('Failed to submit order');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Place Order'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: menuItems.length,
                    itemBuilder: (context, index) {
                      final item = menuItems[index];
                      final isSelected = selectedItem?['_id'] == item['_id'];
                      
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: isSelected ? AppColors.primary.withOpacity(0.1) : Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: isSelected ? AppColors.primary : AppColors.divider,
                            width: isSelected ? 2 : 1,
                          ),
                        ),
                        child: ListTile(
                          title: Text(
                            item['name'],
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: isSelected ? AppColors.primary : AppColors.textPrimary,
                            ),
                          ),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (item['description']?.isNotEmpty == true)
                                Text(item['description']),
                              const SizedBox(height: 4),
                              Text(
                                '₹${item['price']}',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: isSelected ? AppColors.primary : AppColors.textPrimary,
                                ),
                              ),
                            ],
                          ),
                          trailing: isSelected
                              ? const Icon(Icons.check_circle, color: AppColors.primary)
                              : null,
                          onTap: () {
                            setState(() {
                              selectedItem = item;
                            });
                          },
                        ),
                      );
                    },
                  ),
                ),
                if (selectedItem != null)
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Selected: ${selectedItem!['name']}',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _messageController,
                          decoration: const InputDecoration(
                            labelText: 'Your message',
                            border: OutlineInputBorder(),
                            hintText: "I'll come to eat today",
                          ),
                          maxLines: 2,
                        ),
                        const SizedBox(height: 16),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _submitOrder,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                            ),
                            child: const Text('Submit Order'),
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
    );
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }
}