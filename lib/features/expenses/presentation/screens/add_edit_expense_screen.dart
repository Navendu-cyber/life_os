import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/widgets/premium_card.dart';
import '../../../../core/services/image_storage_service.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../bloc/expenses_bloc.dart';
import '../../domain/entities/expense.dart';

class AddEditExpenseScreen extends StatefulWidget {
  final String? expenseId;
  final DateTime? initialDate;

  const AddEditExpenseScreen({super.key, this.expenseId, this.initialDate});

  @override
  State<AddEditExpenseScreen> createState() => _AddEditExpenseScreenState();
}

class _AddEditExpenseScreenState extends State<AddEditExpenseScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _amountController = TextEditingController();
  final _merchantController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedCategory = 'Food';
  String _selectedPaymentMethod = 'UPI';
  DateTime _selectedDate = DateTime.now();
  String? _localReceiptPath;
  bool _isSaving = false;

  final List<String> _categories = [
    'Food',
    'Travel',
    'Shopping',
    'Health',
    'Subscriptions',
    'Family',
    'Friends',
    'Electronics',
    'Education',
    'Entertainment',
    'Bills',
    'Other'
  ];

  final List<String> _paymentMethods = [
    'UPI',
    'Cash',
    'Card',
    'Bank Transfer',
    'Other'
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialDate != null) {
      _selectedDate = widget.initialDate!;
    }
    if (widget.expenseId != null) {
      _loadExpenseData();
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    _merchantController.dispose();
    _descriptionController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _loadExpenseData() {
    final state = context.read<ExpensesBloc>().state;
    if (state is ExpensesLoaded) {
      final expense = state.expenses.firstWhere((e) => e.id == widget.expenseId);
      _amountController.text = expense.amount.toString();
      _merchantController.text = expense.merchant;
      _descriptionController.text = expense.description;
      _notesController.text = expense.notes ?? '';
      _selectedCategory = expense.category;
      _selectedPaymentMethod = expense.paymentMethod;
      _selectedDate = expense.date;
      _localReceiptPath = expense.receiptPath;
    }
  }

  Future<void> _pickReceipt(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      setState(() => _isSaving = true);
      try {
        final path = await ImageStorageService.saveReceipt(File(pickedFile.path));
        setState(() {
          _localReceiptPath = path;
        });
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to save receipt image: $e')),
        );
      } finally {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _selectDate(BuildContext context) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && picked != _selectedDate) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _saveForm() {
    if (!_formKey.currentState!.validate()) return;

    final amount = double.tryParse(_amountController.text) ?? 0.0;
    
    final expense = Expense(
      id: widget.expenseId ?? 'exp_${DateTime.now().millisecondsSinceEpoch}',
      amount: amount,
      category: _selectedCategory,
      merchant: _merchantController.text.trim(),
      description: _descriptionController.text.trim(),
      date: _selectedDate,
      paymentMethod: _selectedPaymentMethod,
      receiptPath: _localReceiptPath,
      notes: _notesController.text.trim().isEmpty ? null : _notesController.text.trim(),
    );

    context.read<ExpensesBloc>().add(AddExpenseEvent(expense));
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.expenseId != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Edit Expense' : 'Add Expense'),
      ),
      body: _isSaving 
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Amount Field
                    TextFormField(
                      controller: _amountController,
                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                      style: context.textTheme.headlineMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: context.colors.primary,
                      ),
                      decoration: InputDecoration(
                        labelText: 'Amount',
                        prefixText: '₹ ',
                        labelStyle: context.textTheme.titleMedium,
                        border: const OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter an amount';
                        if (double.tryParse(value) == null) return 'Please enter a valid number';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Merchant Field
                    TextFormField(
                      controller: _merchantController,
                      decoration: const InputDecoration(
                        labelText: 'Merchant',
                        hintText: 'e.g. Janatha Hotel, Amazon',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter a merchant';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Description Field
                    TextFormField(
                      controller: _descriptionController,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'e.g. Lunch, Charging Cable',
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) return 'Please enter a description';
                        return null;
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Category & Payment Method Row
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedCategory,
                            decoration: const InputDecoration(
                              labelText: 'Category',
                              border: OutlineInputBorder(),
                            ),
                            items: _categories.map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(c),
                            )).toList(),
                            onChanged: (value) {
                              if (value != null) setState(() => _selectedCategory = value);
                            },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.md),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedPaymentMethod,
                            decoration: const InputDecoration(
                              labelText: 'Payment Method',
                              border: OutlineInputBorder(),
                            ),
                            items: _paymentMethods.map((pm) => DropdownMenuItem(
                              value: pm,
                              child: Text(pm),
                            )).toList(),
                            onChanged: (value) {
                              if (value != null) setState(() => _selectedPaymentMethod = value);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Date Selector
                    InkWell(
                      onTap: () => _selectDate(context),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.lg),
                        decoration: BoxDecoration(
                          border: Border.all(color: context.colors.outline),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today_rounded, size: 20),
                            const SizedBox(width: 12),
                            Text(
                              'Date: ${DateFormat('yyyy-MM-dd').format(_selectedDate)}',
                              style: context.textTheme.titleMedium,
                            ),
                            const Spacer(),
                            const Icon(Icons.arrow_drop_down_rounded),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.md),

                    // Receipt Upload
                    Text(
                      'Receipt Image',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    _buildReceiptSection(),
                    const SizedBox(height: AppSpacing.md),

                    // Notes Field
                    TextFormField(
                      controller: _notesController,
                      maxLines: 3,
                      decoration: const InputDecoration(
                        labelText: 'Notes (Optional)',
                        hintText: 'Add additional details...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),

                    // Save Button
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: context.colors.primary,
                          foregroundColor: context.colors.onPrimary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        onPressed: _saveForm,
                        child: Text(
                          isEdit ? 'Save Changes' : 'Add Expense',
                          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildReceiptSection() {
    if (_localReceiptPath != null) {
      return PremiumCard(
        padding: const EdgeInsets.all(8),
        child: Column(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.file(
                File(_localReceiptPath!),
                height: 200,
                width: double.infinity,
                fit: BoxFit.cover,
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton.icon(
                  onPressed: () => setState(() => _localReceiptPath = null),
                  icon: const Icon(Icons.delete_outline_rounded, color: Colors.red),
                  label: const Text('Remove', style: TextStyle(color: Colors.red)),
                ),
              ],
            ),
          ],
        ),
      );
    }

    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            ),
            onPressed: () => _pickReceipt(ImageSource.camera),
            icon: const Icon(Icons.camera_alt_outlined),
            label: const Text('Take Photo'),
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        Expanded(
          child: OutlinedButton.icon(
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
            ),
            onPressed: () => _pickReceipt(ImageSource.gallery),
            icon: const Icon(Icons.photo_library_outlined),
            label: const Text('Gallery'),
          ),
        ),
      ],
    );
  }
}
