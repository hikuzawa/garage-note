import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../core/formatters.dart';
import '../../data/database/database.dart';
import '../shared/widgets.dart';

class ExpenseFormScreen extends ConsumerStatefulWidget {
  const ExpenseFormScreen({
    required this.vehicleId,
    super.key,
    this.expenseId,
  });

  final String vehicleId;
  final String? expenseId;

  bool get isNew => expenseId == null;

  @override
  ConsumerState<ExpenseFormScreen> createState() => _ExpenseFormScreenState();
}

class _ExpenseFormScreenState extends ConsumerState<ExpenseFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _note = TextEditingController();

  ExpenseCategory _category = ExpenseCategory.other;
  DateTime _spentAt = DateTime.now();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    if (widget.isNew) {
      setState(() => _loading = false);
      return;
    }
    final expense = await ref
        .read(costRepositoryProvider)
        .getExpense(widget.expenseId!);
    if (!mounted) return;
    if (expense != null) {
      _title.text = expense.title;
      _amount.text = expense.amount.toString();
      _note.text = expense.note ?? '';
      _category = expense.category;
      _spentAt = expense.spentAt;
    }
    setState(() => _loading = false);
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final companion = ExpensesCompanion(
      vehicleId: Value(widget.vehicleId),
      category: Value(_category),
      spentAt: Value(_spentAt),
      amount: Value(int.parse(_amount.text.trim())),
      title: Value(_title.text.trim()),
      note: Value(_note.text.trim().isEmpty ? null : _note.text.trim()),
    );

    final repo = ref.read(costRepositoryProvider);
    if (widget.isNew) {
      await repo.createExpense(companion);
    } else {
      await repo.updateExpense(widget.expenseId!, companion);
    }
    if (mounted) Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isNew ? '費用を記録' : '費用を編集'),
        actions: [
          if (!widget.isNew)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () async {
                final ok = await confirmDelete(
                  context,
                  title: 'この費用を削除しますか？',
                  message: '集計から除かれます。',
                );
                if (!ok) return;
                await ref
                    .read(costRepositoryProvider)
                    .deleteExpense(widget.expenseId!);
                if (context.mounted) Navigator.pop(context, true);
              },
            ),
          TextButton(onPressed: _save, child: const Text('保存')),
          const SizedBox(width: 8),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
          children: [
            SectionCard(
              title: '費用',
              icon: Icons.payments_outlined,
              child: Column(
                children: [
                  DropdownButtonFormField<ExpenseCategory>(
                    initialValue: _category,
                    decoration: const InputDecoration(labelText: 'カテゴリ'),
                    items: [
                      for (final c in ExpenseCategory.values)
                        DropdownMenuItem(value: c, child: Text(c.label)),
                    ],
                    onChanged: (v) => setState(
                      () => _category = v ?? ExpenseCategory.other,
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _title,
                    decoration: const InputDecoration(labelText: '内容 *'),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? '内容を入力してください'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _amount,
                    decoration: const InputDecoration(
                      labelText: '金額 *',
                      prefixText: '¥',
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    validator: (v) =>
                        (v == null || int.tryParse(v.trim()) == null)
                        ? '金額を入力してください'
                        : null,
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () async {
                      final picked = await showDatePicker(
                        context: context,
                        initialDate: _spentAt,
                        firstDate: DateTime(1990),
                        lastDate: DateTime.now(),
                      );
                      if (picked != null) setState(() => _spentAt = picked);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                        labelText: '支出日',
                        suffixIcon: Icon(Icons.calendar_today, size: 18),
                      ),
                      child: Text(Fmt.date(_spentAt)),
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextFormField(
                    controller: _note,
                    decoration: const InputDecoration(labelText: 'メモ'),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
