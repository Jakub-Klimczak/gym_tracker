import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../domain/services/photo_service.dart';
import '../../domain/models/meal.dart';
import '../../l10n/generated/app_localizations.dart';
import 'meals_view_model.dart';
import '../core/widgets/empty_message.dart';

class MealsScreen extends StatelessWidget {
  const MealsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final meals = context.watch<MealsViewModel>().items;
    return Scaffold(
      appBar: AppBar(title: Text(l.meals)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addMeal,
        onPressed: () => context.push('/meals/new'),
        child: const Icon(Icons.add),
      ),
      body: ListView.builder(
        itemCount: meals.isEmpty ? 1 : meals.length,
        itemBuilder: (context, index) {
          if (meals.isEmpty) return EmptyMessage(l.noMeals);
          final meal = meals[index];
          return ListTile(
            leading: meal.photo == null
                ? const Icon(Icons.restaurant)
                : Image.memory(
                    base64Decode(meal.photo!),
                    width: 48,
                    height: 48,
                    fit: BoxFit.cover,
                  ),
            title: Text(meal.name),
            subtitle: Text('${meal.calories} kcal'),
          );
        },
      ),
    );
  }
}

class MealFormScreen extends StatefulWidget {
  const MealFormScreen({super.key});
  @override
  State<MealFormScreen> createState() => _MealFormScreenState();
}

class _MealFormScreenState extends State<MealFormScreen> {
  final key = GlobalKey<FormState>();
  final name = TextEditingController();
  final calories = TextEditingController();
  Uint8List? photo;

  @override
  void dispose() {
    name.dispose();
    calories.dispose();
    super.dispose();
  }

  Future<void> pick() async {
    final service = context.read<PhotoService>();
    try {
      final selected = await service.pickPhoto();
      if (mounted && selected != null) setState(() => photo = selected);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context)!.photoFailed)),
        );
      }
    }
  }

  Future<void> save() async {
    if (!key.currentState!.validate()) return;
    final vm = context.read<MealsViewModel>();
    await vm.add(
      Meal(
        name: name.text.trim(),
        calories: int.parse(calories.text),
        photo: photo == null ? null : base64Encode(photo!),
      ),
    );
    if (mounted) context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(l.addMeal)),
      body: Form(
        key: key,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: name,
              decoration: InputDecoration(labelText: l.mealName),
              validator: (v) =>
                  v == null || v.trim().isEmpty ? l.requiredField : null,
            ),
            TextFormField(
              controller: calories,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.mealCalories),
              validator: (v) {
                final n = int.tryParse(v ?? '');
                return n == null || n < 1 ? l.invalidCalories : null;
              },
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: pick,
              icon: const Icon(Icons.photo_library_outlined),
              label: Text(photo == null ? l.pickPhoto : l.photoSelected),
            ),
            if (photo != null) Image.memory(photo!, height: 160),
            const SizedBox(height: 16),
            FilledButton(onPressed: save, child: Text(l.save)),
          ],
        ),
      ),
    );
  }
}
