import 'package:flutter/material.dart';
import 'package:flutter_form_builder/flutter_form_builder.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:form_builder_validators/form_builder_validators.dart';

import 'health_data_service.dart';
import 'health_reading.dart';

class LogReadingScreen extends StatefulWidget {
  const LogReadingScreen({super.key});

  @override
  State<LogReadingScreen> createState() => _LogReadingScreenState();
}

class _LogReadingScreenState extends State<LogReadingScreen> {
  final _formKey = GlobalKey<FormBuilderState>();
  String? _selectedMetric;

  @override
  Widget build(BuildContext context) {
    final healthDataService = Provider.of<HealthDataService>(context);
    final readingInputs = healthDataService.getReadingInputs();

    return Scaffold(
      appBar: AppBar(title: const Text('Log New Reading')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: FormBuilder(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: <Widget>[
                FormBuilderDropdown(
                  name: 'metricName',
                  decoration: const InputDecoration(labelText: 'Metric'),
                  items: readingInputs
                      .map((input) => DropdownMenuItem(
                            value: input['name'] as String,
                            child: Text(input['name'] as String),
                          ))
                      .toList(),
                  onChanged: (value) {
                    setState(() {
                      _selectedMetric = value;
                    });
                  },
                  validator: FormBuilderValidators.required(),
                ),
                if (_selectedMetric != null)
                  ..._buildMetricFields(readingInputs
                      .firstWhere((i) => i['name'] == _selectedMetric)),
                FormBuilderDateTimePicker(
                  name: 'timestamp',
                  decoration: const InputDecoration(labelText: 'Time'),
                  inputType: InputType.both,
                  initialValue: DateTime.now(),
                  format: DateFormat('y-M-d H:m'),
                ),
                const SizedBox(height: 16.0),
                ElevatedButton(
                  child: const Text('Save Reading'),
                  onPressed: () {
                    if (_formKey.currentState!.saveAndValidate()) {
                      final formData = _formKey.currentState!.value;
                      final newReading = HealthReading(
                        id: DateTime.now().millisecondsSinceEpoch.toString(),
                        metricName: formData['metricName'],
                        value: double.parse(formData['Value'] ?? '0'),
                        unit: (readingInputs.firstWhere((i) =>
                                i['name'] ==
                                formData['metricName'])['fields'] as List)
                            .first['unit'],
                        timestamp: formData['timestamp'],
                        status: 'Normal', // Add logic to determine status
                      );

                      healthDataService.saveNewReading(newReading, true);
                      Navigator.of(context).pop();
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

  List<Widget> _buildMetricFields(Map<String, dynamic> metricInput) {
    final fields = metricInput['fields'] as List<Map<String, dynamic>>;
    final contextOptions = metricInput['context'] as List<String>?;

    return [
      ...fields.map((field) {
        return FormBuilderTextField(
          name: field['name'] as String,
          decoration: InputDecoration(labelText: field['name'] as String),
          keyboardType: TextInputType.number,
          validator: FormBuilderValidators.compose([
            FormBuilderValidators.required(),
            FormBuilderValidators.numeric(),
          ]),
        );
      }),
      if (contextOptions != null)
        FormBuilderDropdown(
          name: 'context',
          decoration: const InputDecoration(labelText: 'Context'),
          items: contextOptions
              .map((option) => DropdownMenuItem(
                    value: option,
                    child: Text(option),
                  ))
              .toList(),
        ),
    ];
  }
}
