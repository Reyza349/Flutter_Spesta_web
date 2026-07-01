import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_text_styles.dart';
import '../../core/utils/currency_formatter.dart';
import '../../data/models/group.dart';
import '../../data/models/expense.dart';
import '../../data/models/member.dart';
import '../../domain/providers/group_provider.dart';
import '../../domain/providers/expense_provider.dart';

class TransactionScreen extends ConsumerStatefulWidget {
  final String groupId;

  const TransactionScreen({super.key, required this.groupId});

  @override
  ConsumerState<TransactionScreen> createState() => _TransactionScreenState();
}

class _TransactionScreenState extends ConsumerState<TransactionScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();

  String _selectedCategory = 'Makanan';
  String? _selectedPayerId;
  final Set<String> _selectedSplitMembers = {};

  final List<Map<String, dynamic>> _categories = [
    {'name': 'Makanan', 'icon': Icons.restaurant, 'color': AppColors.catFood},
    {
      'name': 'Transportasi',
      'icon': Icons.directions_car,
      'color': AppColors.catTransport,
    },
    {'name': 'Akomodasi', 'icon': Icons.hotel, 'color': AppColors.catHotel},
    {
      'name': 'Tiket',
      'icon': Icons.confirmation_number,
      'color': AppColors.catTicket,
    },
    {
      'name': 'Lainnya',
      'icon': Icons.receipt_long,
      'color': AppColors.textSecondary,
    },
  ];

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final groups = ref.watch(groupListProvider);
    final group = groups.firstWhere(
      (g) => g.id == widget.groupId,
      orElse: () => Group(name: ''),
    );

    if (group.name.isEmpty) {
      return const SizedBox.shrink();
    }

    final members = group.members;

    // Set default values if not initialized
    if (_selectedPayerId == null && members.isNotEmpty) {
      _selectedPayerId = members.first.id;
      for (final m in members) {
        _selectedSplitMembers.add(m.id);
      }
    }

    final double amountValue = double.tryParse(_amountController.text) ?? 0.0;
    final int splitCount = _selectedSplitMembers.length;
    final double perPersonShare = splitCount > 0
        ? amountValue / splitCount
        : 0.0;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border, width: 0.5),
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Dialog
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Tambah Transaksi',
                    style: AppTextStyles.titleMedium,
                  ),
                  IconButton(
                    icon: const Icon(
                      Icons.close,
                      color: AppColors.textSecondary,
                      size: 18,
                    ),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
              const Divider(height: 1, color: AppColors.border),
              const SizedBox(height: 16),

              // Title input
              const Text('JUDUL TRANSAKSI', style: AppTextStyles.label),
              const SizedBox(height: 6),
              TextFormField(
                controller: _titleController,
                style: AppTextStyles.bodyMedium,
                decoration: InputDecoration(
                  hintText: 'Misal: Sate Rembiga, Tiket Feri',
                  hintStyle: AppTextStyles.meta,
                  filled: true,
                  fillColor: AppColors.surface3,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Judul tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Amount input
              const Text('NOMINAL (RP)', style: AppTextStyles.label),
              const SizedBox(height: 6),
              TextFormField(
                controller: _amountController,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                style: AppTextStyles.bodyMedium.copyWith(
                  color: AppColors.green,
                ),
                decoration: InputDecoration(
                  hintText: '0',
                  hintStyle: AppTextStyles.meta,
                  filled: true,
                  fillColor: AppColors.surface3,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
                onChanged: (_) {
                  setState(() {});
                },
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Nominal tidak boleh kosong';
                  }
                  final double? parsed = double.tryParse(value);
                  if (parsed == null || parsed <= 0) {
                    return 'Nominal harus lebih besar dari 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Category Picker
              const Text('KATEGORI', style: AppTextStyles.label),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categories.map((cat) {
                  final isSelected =
                      _selectedCategory.toLowerCase() ==
                      cat['name'].toString().toLowerCase();
                  final Color catColor = cat['color'] as Color;
                  return ChoiceChip(
                    label: Text(
                      cat['name'].toString(),
                      style: AppTextStyles.label.copyWith(
                        color: isSelected
                            ? const Color(0xFF0A0A0A)
                            : AppColors.textSecondary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: catColor,
                    backgroundColor: AppColors.surface3,
                    checkmarkColor: const Color(0xFF0A0A0A),
                    onSelected: (selected) {
                      if (selected) {
                        setState(() {
                          _selectedCategory = cat['name'].toString();
                        });
                      }
                    },
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected ? catColor : Colors.transparent,
                        width: 0.5,
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),

              // Payer Dropdown
              const Text('DIBAYAR OLEH', style: AppTextStyles.label),
              const SizedBox(height: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                decoration: BoxDecoration(
                  color: AppColors.surface3,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: _selectedPayerId,
                    dropdownColor: AppColors.surface,
                    style: AppTextStyles.bodyMedium,
                    isExpanded: true,
                    icon: const Icon(
                      Icons.arrow_drop_down,
                      color: AppColors.textSecondary,
                    ),
                    items: members.map((m) {
                      return DropdownMenuItem<String>(
                        value: m.id,
                        child: Text(m.name),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() {
                          _selectedPayerId = val;
                        });
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Split Options
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('DIBAGI KE', style: AppTextStyles.label),
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        if (_selectedSplitMembers.length == members.length) {
                          _selectedSplitMembers.clear();
                        } else {
                          for (final m in members) {
                            _selectedSplitMembers.add(m.id);
                          }
                        }
                      });
                    },
                    child: Text(
                      _selectedSplitMembers.length == members.length
                          ? 'Hapus Semua'
                          : 'Pilih Semua',
                      style: AppTextStyles.label.copyWith(
                        color: AppColors.green,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                constraints: const BoxConstraints(maxHeight: 180),
                decoration: BoxDecoration(
                  color: AppColors.surface3,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: members.length,
                  itemBuilder: (context, index) {
                    final member = members[index];
                    final isChecked = _selectedSplitMembers.contains(member.id);
                    return CheckboxListTile(
                      value: isChecked,
                      title: Text(member.name, style: AppTextStyles.bodyMedium),
                      subtitle: isChecked && perPersonShare > 0
                          ? Text(
                              'Porsi: ${CurrencyFormatter.format(perPersonShare)}',
                              style: AppTextStyles.meta.copyWith(
                                color: AppColors.green,
                              ),
                            )
                          : null,
                      activeColor: AppColors.green,
                      checkColor: const Color(0xFF0A0A0A),
                      dense: true,
                      onChanged: (val) {
                        setState(() {
                          if (val == true) {
                            _selectedSplitMembers.add(member.id);
                          } else {
                            _selectedSplitMembers.remove(member.id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
              const SizedBox(height: 24),

              // Save Button
              SizedBox(
                width: double.infinity,
                height: 44,
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      if (_selectedSplitMembers.isEmpty) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Pilih minimal satu anggota untuk pembagian biaya',
                            ),
                            backgroundColor: AppColors.red,
                          ),
                        );
                        return;
                      }

                      // Hitung splitAmounts
                      final Map<String, double> splitAmounts = {};
                      for (final mId in _selectedSplitMembers) {
                        splitAmounts[mId] = perPersonShare;
                      }

                      final expense = Expense(
                        groupId: widget.groupId,
                        title: _titleController.text.trim(),
                        amount: amountValue,
                        paidByMemberId: _selectedPayerId!,
                        splitAmounts: splitAmounts,
                        category: _selectedCategory,
                      );

                      ref
                          .read(expenseListProvider(widget.groupId).notifier)
                          .addExpense(expense);
                      Navigator.of(context).pop();
                    }
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.green,
                    foregroundColor: const Color(0xFF0A0A0A),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: Text(
                    'Simpan Transaksi',
                    style: AppTextStyles.bodySmallBold.copyWith(
                      fontSize: 13,
                      color: const Color(0xFF0A0A0A),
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
}
