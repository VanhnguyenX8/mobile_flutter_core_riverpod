import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_flutter_core/core/error/failure.dart';
import 'package:mobile_flutter_core/core/error/result.dart';
import 'package:mobile_flutter_core/features/products/domain/entities/product.dart';
import 'package:mobile_flutter_core/features/products/presentation/product_providers.dart';
import 'package:mobile_flutter_core/l10n/l10n.dart';
import 'package:mobile_flutter_core/shared/design_system/theme_context.dart';
import 'package:mobile_flutter_core/shared/extensions/failure_message.dart';
import 'package:mobile_flutter_core/shared/forms/validators.dart';
import 'package:mobile_flutter_core/shared/layout/responsive.dart';
import 'package:mobile_flutter_core/shared/widgets/app_button.dart';
import 'package:mobile_flutter_core/shared/widgets/app_snackbar.dart';
import 'package:mobile_flutter_core/shared/widgets/app_text_field.dart';
import 'package:mobile_flutter_core/shared/widgets/state_views.dart';

/// Tạo mới ([productId] `null`) hoặc sửa product.
class ProductFormPage extends ConsumerWidget {
  const new({required this.onSaved, this.productId, super.key});

  final int? productId;
  final ValueChanged<Product> onSaved;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final id = productId;
    final title = Text(
      id == null ? l10n.productCreateTitle : l10n.productEditTitle,
    );

    if (id == null) {
      return Scaffold(
        appBar: AppBar(title: title),
        body: _ProductForm(onSaved: onSaved),
      );
    }

    // Sửa: chờ có dữ liệu product rồi mới dựng form (điền sẵn giá trị).
    final existing = ref.watch(productDetailProvider(id));
    return Scaffold(
      appBar: AppBar(title: title),
      body: switch (existing) {
        AsyncValue(:final value?) => _ProductForm(
          initial: value,
          onSaved: onSaved,
        ),
        AsyncValue(:final error?) => ErrorView(
          message: error is Failure
              ? error.localizedMessage(l10n)
              : l10n.errorGeneric,
          onRetry: () => ref.invalidate(productDetailProvider(id)),
        ),
        _ => const LoadingView(),
      },
    );
  }
}

class _ProductForm extends ConsumerStatefulWidget {
  const new({required this.onSaved, this.initial});

  final Product? initial;
  final ValueChanged<Product> onSaved;

  @override
  ConsumerState<_ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends ConsumerState<_ProductForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _description;
  late final TextEditingController _category;
  late final TextEditingController _price;
  late final TextEditingController _stock;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _title = TextEditingController(text: initial?.title);
    _description = TextEditingController(text: initial?.description);
    _category = TextEditingController(text: initial?.category);
    _price = TextEditingController(text: initial?.price.toString());
    _stock = TextEditingController(text: initial?.stock.toString());
  }

  @override
  void dispose() {
    for (final c in [_title, _description, _category, _price, _stock]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final draft = ProductDraft(
      title: _title.text.trim(),
      description: _description.text.trim(),
      category: _category.text.trim(),
      price: double.parse(_price.text.trim()),
      stock: int.parse(_stock.text.trim()),
    );
    final result = await ref
        .read(productMutationProvider.notifier)
        .save(id: widget.initial?.id, draft: draft);
    if (!mounted) return;
    final l10n = context.l10n;
    switch (result) {
      case Success(:final value):
        AppSnackbar.show(
          context,
          message: l10n.productSaved,
          type: AppSnackbarType.success,
        );
        widget.onSaved(value);
      case Err(:final failure):
        AppSnackbar.show(
          context,
          message: failure.localizedMessage(l10n),
          type: AppSnackbarType.error,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final spacing = context.spacing;
    final required = Validators.required(l10n);
    final busy = ref.watch(productMutationProvider).isLoading;
    final gap = SizedBox(height: spacing.md);

    return MaxWidthBox(
      maxWidth: 640,
      child: Form(
        key: _formKey,
        child: ListView(
          padding: EdgeInsets.all(spacing.lg),
          children: [
            AppTextField(
              controller: _title,
              label: l10n.productName,
              textInputAction: TextInputAction.next,
              validator: required,
            ),
            gap,
            _CategoryField(controller: _category),
            gap,
            AppTextField(
              controller: _price,
              label: l10n.productPrice,
              prefixIcon: Icons.attach_money,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp('[0-9.]')),
              ],
              textInputAction: TextInputAction.next,
              validator: Validators.compose([
                required,
                Validators.positiveNumber(l10n),
              ]),
            ),
            gap,
            AppTextField(
              controller: _stock,
              label: l10n.productStockField,
              prefixIcon: Icons.inventory_2_outlined,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.next,
              validator: Validators.compose([
                required,
                Validators.nonNegativeInt(l10n),
              ]),
            ),
            gap,
            AppTextField(
              controller: _description,
              label: l10n.productDescription,
              keyboardType: TextInputType.multiline,
              maxLines: 5,
            ),
            SizedBox(height: spacing.xl),
            AppButton(
              label: l10n.commonSave,
              icon: Icons.check,
              isLoading: busy,
              expand: true,
              onPressed: _save,
            ),
          ],
        ),
      ),
    );
  }
}

/// Chọn danh mục từ server. Chưa tải được (đang tải, offline) thì cho nhập
/// tay, để form vẫn dùng được.
class _CategoryField extends ConsumerWidget {
  const new({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final categories = ref.watch(productCategoriesProvider).value;

    if (categories == null || categories.isEmpty) {
      return AppTextField(
        controller: controller,
        label: l10n.productCategory,
        prefixIcon: Icons.category_outlined,
        textInputAction: TextInputAction.next,
        validator: Validators.required(l10n),
      );
    }

    final current = controller.text.trim();
    final options = {...categories, if (current.isNotEmpty) current}.toList()
      ..sort();
    return DropdownButtonFormField<String>(
      initialValue: current.isEmpty ? null : current,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: l10n.productCategory,
        prefixIcon: const Icon(Icons.category_outlined),
      ),
      items: [
        for (final option in options)
          DropdownMenuItem(value: option, child: Text(option)),
      ],
      validator: (value) =>
          (value == null || value.isEmpty) ? l10n.validationRequired : null,
      onChanged: (value) => controller.text = value ?? '',
    );
  }
}
