import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/billing_cycle.dart';
import '../models/subscription.dart';
import '../models/subscription_category.dart';
import '../services/auth_service.dart';
import '../services/subscription_repository.dart';
import '../utils/formatters.dart';
import '../utils/id_generator.dart';
import '../utils/validators.dart';
import '../widgets/app_text_field.dart';
import '../widgets/category_avatar.dart';
import '../widgets/common.dart';
import '../widgets/primary_button.dart';

/// Formulário para criar ([existing] == null) ou editar uma subscrição.
///
/// Fecha com `Navigator.pop(context, true)` quando grava com sucesso, para
/// o ecrã anterior poder mostrar a mensagem de confirmação.
class SubscriptionFormScreen extends StatefulWidget {
  const SubscriptionFormScreen({super.key, this.existing});

  final Subscription? existing;

  @override
  State<SubscriptionFormScreen> createState() => _SubscriptionFormScreenState();
}

class _SubscriptionFormScreenState extends State<SubscriptionFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _price;
  late final TextEditingController _notes;
  late BillingCycle _cycle;
  late SubscriptionCategory _category;
  DateTime? _nextBillingDate;
  late bool _active;
  String? _dateError;
  bool _saving = false;

  bool get _isEditing => widget.existing != null;

  @override
  void initState() {
    super.initState();
    final s = widget.existing;
    _name = TextEditingController(text: s?.name ?? '');
    _price = TextEditingController(
      text: s == null ? '' : s.price.toStringAsFixed(2).replaceAll('.', ','),
    );
    _notes = TextEditingController(text: s?.notes ?? '');
    _cycle = s?.cycle ?? BillingCycle.monthly;
    _category = s?.category ?? SubscriptionCategory.streaming;
    _nextBillingDate = s?.upcomingBillingDate;
    _active = s?.active ?? true;
  }

  @override
  void dispose() {
    _name.dispose();
    _price.dispose();
    _notes.dispose();
    super.dispose();
  }

  /// Impede dois registos com o mesmo nome para o mesmo utilizador.
  String? _validateName(String? value) {
    final basic = Validators.name(value);
    if (basic != null) return basic;
    final userId = context.read<AuthService>().currentUser?.id;
    if (userId == null) return null;
    final normalized = value!.trim().toLowerCase();
    final duplicate = context
        .read<SubscriptionRepository>()
        .forUser(userId)
        .any((s) =>
            s.id != widget.existing?.id &&
            s.name.trim().toLowerCase() == normalized);
    return duplicate ? 'Já tem uma subscrição com este nome.' : null;
  }

  Future<void> _pickDate() async {
    final today = DateUtils.dateOnly(DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: _nextBillingDate ?? today,
      firstDate: today.subtract(const Duration(days: 365)),
      lastDate: today.add(const Duration(days: 365 * 5)),
      helpText: 'Data da próxima cobrança',
    );
    if (picked != null) {
      setState(() {
        _nextBillingDate = picked;
        _dateError = null;
      });
    }
  }

  Future<void> _submit() async {
    final fieldsValid = _formKey.currentState!.validate();
    if (_nextBillingDate == null) {
      setState(() => _dateError = 'Escolha a data da próxima cobrança.');
    }
    if (!fieldsValid || _nextBillingDate == null) return;

    final user = context.read<AuthService>().currentUser;
    if (user == null) return;

    setState(() => _saving = true);
    final repo = context.read<SubscriptionRepository>();
    final price = Validators.parsePrice(_price.text)!;
    final existing = widget.existing;

    final subscription = existing == null
        ? Subscription(
            id: generateId(),
            userId: user.id,
            name: _name.text.trim(),
            price: price,
            cycle: _cycle,
            category: _category,
            nextBillingDate: _nextBillingDate!,
            notes: _notes.text.trim(),
            active: _active,
            createdAt: DateTime.now(),
          )
        : existing.copyWith(
            name: _name.text.trim(),
            price: price,
            cycle: _cycle,
            category: _category,
            nextBillingDate: _nextBillingDate,
            notes: _notes.text.trim(),
            active: _active,
          );

    await repo.save(subscription);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final parsedPrice = Validators.parsePrice(_price.text);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Editar subscrição' : 'Nova subscrição'),
      ),
      body: SingleChildScrollView(
        child: ResponsiveCenter(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppTextField(
                  controller: _name,
                  label: 'Nome do serviço',
                  hint: 'Ex.: Netflix',
                  icon: Icons.label_outline,
                  textCapitalization: TextCapitalization.sentences,
                  textInputAction: TextInputAction.next,
                  maxLength: 50,
                  validator: _validateName,
                ),
                const SizedBox(height: 8),
                AppTextField(
                  controller: _price,
                  label: 'Preço (€)',
                  hint: 'Ex.: 9,99',
                  icon: Icons.euro,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  // Só aceita algarismos e separador decimal.
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]')),
                  ],
                  validator: Validators.price,
                  onChanged: (_) => setState(() {}), // atualiza a pré-visualização
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<BillingCycle>(
                  value: _cycle,
                  decoration: _decoration('Periodicidade', Icons.repeat),
                  items: [
                    for (final c in BillingCycle.values)
                      DropdownMenuItem(value: c, child: Text(c.label)),
                  ],
                  onChanged: (c) => setState(() => _cycle = c ?? _cycle),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<SubscriptionCategory>(
                  value: _category,
                  decoration: _decoration('Categoria', Icons.category_outlined),
                  items: [
                    for (final c in SubscriptionCategory.values)
                      DropdownMenuItem(
                        value: c,
                        child: Row(
                          children: [
                            CategoryAvatar(category: c, size: 28),
                            const SizedBox(width: 12),
                            Text(c.label),
                          ],
                        ),
                      ),
                  ],
                  onChanged: (c) => setState(() => _category = c ?? _category),
                ),
                const SizedBox(height: 16),
                // Campo de data: abre o calendário ao tocar.
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: _pickDate,
                  child: InputDecorator(
                    decoration: _decoration(
                      'Próxima cobrança',
                      Icons.event,
                    ).copyWith(errorText: _dateError),
                    child: Text(
                      _nextBillingDate == null
                          ? 'Escolher data'
                          : Fmt.date(_nextBillingDate!),
                      style: _nextBillingDate == null
                          ? theme.textTheme.bodyLarge?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant)
                          : theme.textTheme.bodyLarge,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                AppTextField(
                  controller: _notes,
                  label: 'Notas (opcional)',
                  hint: 'Ex.: plano familiar, fidelização…',
                  icon: Icons.notes,
                  maxLines: 3,
                  maxLength: 200,
                ),
                SwitchListTile(
                  value: _active,
                  onChanged: (v) => setState(() => _active = v),
                  title: const Text('Subscrição ativa'),
                  subtitle: const Text(
                      'As subscrições pausadas não contam para os totais.'),
                  contentPadding: EdgeInsets.zero,
                ),
                if (parsedPrice != null && parsedPrice > 0) ...[
                  const SizedBox(height: 8),
                  Card(
                    margin: EdgeInsets.zero,
                    color: theme.colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        'Equivale a ${Fmt.money(parsedPrice * _cycle.monthlyFactor)} '
                        'por mês e ${Fmt.money(parsedPrice * _cycle.monthlyFactor * 12)} '
                        'por ano.',
                        style: TextStyle(
                            color: theme.colorScheme.onPrimaryContainer),
                      ),
                    ),
                  ),
                ],
                const SizedBox(height: 24),
                PrimaryButton(
                  label: _isEditing ? 'Guardar alterações' : 'Adicionar',
                  icon: Icons.save_outlined,
                  loading: _saving,
                  onPressed: _submit,
                ),
                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) => InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
        filled: true,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      );
}
