import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_spacing.dart';
import '../../../../core/extensions/context_extensions.dart';
import '../bloc/expenses_bloc.dart';
import '../../domain/entities/expense.dart';

class ExpenseDetailScreen extends StatelessWidget {
  final String expenseId;

  const ExpenseDetailScreen({super.key, required this.expenseId});

  void _deleteExpense(BuildContext context) {
    showDialog(
      context: context,
      builder: (dialogCtx) => AlertDialog(
        title: const Text('Delete Expense'),
        content: const Text(
            'Are you sure you want to delete this expense? This action is permanent.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogCtx),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              context.read<ExpensesBloc>().add(DeleteExpenseEvent(expenseId));
              Navigator.pop(dialogCtx); // close dialog
              context.pop(); // pop details screen
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ExpensesBloc, ExpensesState>(
      builder: (context, state) {
        if (state is ExpensesLoading) {
          return const Scaffold(
              body: Center(child: CircularProgressIndicator()));
        }

        if (state is ExpensesLoaded) {
          final expense = state.expenses.firstWhere(
            (e) => e.id == expenseId,
            orElse: () => Expense(
              id: '',
              amount: 0,
              category: '',
              merchant: '',
              description: '',
              date: DateTime(1970),
              paymentMethod: '',
            ),
          );

          if (expense.id.isEmpty) {
            return const Scaffold(
                body: Center(child: Text('Expense not found')));
          }

          return Scaffold(
            appBar: AppBar(
              title: const Text('Expense Details'),
              actions: [
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => context.push('/expenses/edit/$expenseId'),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline_rounded,
                      color: Colors.red),
                  onPressed: () => _deleteExpense(context),
                ),
              ],
            ),
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(AppSpacing.screenPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Amount Card
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
                    decoration: BoxDecoration(
                      color: context.colors.primary.withOpacity(0.06),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Column(
                      children: [
                        Text(
                          '₹${expense.amount.toStringAsFixed(2)}',
                          style: context.textTheme.displayMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                            color: context.colors.primary,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          expense.category.toUpperCase(),
                          style: context.textTheme.labelMedium?.copyWith(
                            letterSpacing: 1.2,
                            fontWeight: FontWeight.bold,
                            color: context.colors.secondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),

                  // Detail Metadata
                  _buildDetailRow(context, 'Merchant', expense.merchant),
                  const Divider(),
                  _buildDetailRow(context, 'Description', expense.description),
                  const Divider(),
                  _buildDetailRow(
                    context,
                    'Date & Time',
                    DateFormat('yyyy-MM-dd HH:mm').format(expense.date),
                  ),
                  const Divider(),
                  _buildDetailRow(
                      context, 'Payment Method', expense.paymentMethod),
                  const Divider(),

                  if (expense.notes != null && expense.notes!.isNotEmpty) ...[
                    _buildDetailRow(context, 'Notes', expense.notes!),
                    const Divider(),
                  ],
                  const SizedBox(height: AppSpacing.xl),

                  // Receipt Picture
                  if (expense.receiptPath != null) ...[
                    Text(
                      'Receipt Image',
                      style: context.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    InkWell(
                      onTap: () =>
                          _showFullImage(context, expense.receiptPath!),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Hero(
                          tag: 'receipt_${expense.id}',
                          child: Image.file(
                            File(expense.receiptPath!),
                            width: double.infinity,
                            height: 250,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Tap photo to view full screen',
                        style: context.textTheme.bodySmall,
                      ),
                    ),
                  ],
                ],
              ),
            ),
          );
        }

        return const Scaffold(
            body: Center(child: Text('Something went wrong')));
      },
    );
  }

  Widget _buildDetailRow(BuildContext context, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: context.textTheme.titleMedium?.copyWith(
                color: context.colors.secondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: context.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showFullImage(BuildContext context, String path) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.transparent,
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          body: Center(
            child: Hero(
              tag: 'receipt_$expenseId',
              child: InteractiveViewer(
                child: Image.file(File(path)),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
