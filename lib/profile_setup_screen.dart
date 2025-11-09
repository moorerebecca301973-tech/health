import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';

import 'dashboard_screen.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormBuilderState>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profile Setup')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FormBuilder(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                FormBuilderCheckboxGroup(
                  name: 'existingConditions',
                  decoration:
                      const InputDecoration(labelText: 'Existing Conditions'),
                  options: const [
                    FormBuilderFieldOption(value: 'Hypertension'),
                    FormBuilderFieldOption(value: 'Diabetes'),
                    FormBuilderFieldOption(value: 'High Cholesterol'),
                  ],
                ),
                FormBuilderTextField(
                  name: 'targetWeight',
                  decoration:
                      const InputDecoration(labelText: 'Target Weight/BMI'),
                  keyboardType: TextInputType.number,
                ),
                FormBuilderDropdown(
                  name: 'goal',
                  decoration: const InputDecoration(labelText: 'Goal'),
                  items: const [
                    DropdownMenuItem(
                        value: 'Manage Blood Sugar',
                        child: Text('Manage Blood Sugar')),
                    DropdownMenuItem(
                        value: 'Lose Weight', child: Text('Lose Weight')),
                    DropdownMenuItem(
                        value: 'Improve Fitness',
                        child: Text('Improve Fitness')),
                  ],
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  child: const Text('Finish'),
                  onPressed: () {
                    if (_formKey.currentState!.saveAndValidate()) {
                      // In a real app, you would save this data.
                      if (!mounted) return;
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                            builder: (context) => const DashboardScreen()),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
