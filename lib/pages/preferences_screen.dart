import 'package:flutter/material.dart';
import 'package:witchcraft/providers/configuration_data.dart';
import 'package:provider/provider.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _formKey = GlobalKey<FormState>();
  final List<String> _amounts = [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    '10',
  ];

  @override
  Widget build(BuildContext context) {
    final config = context.watch<ConfigurationData>();

    final String currentSize = config.cardAmount.toString();
    return Scaffold(
      appBar: AppBar(title: Text('Configuración')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(8.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: DropdownButtonFormField<String>(
                  dropdownColor: Colors.white,
                  focusColor: Colors.white,
                  decoration: const InputDecoration(
                    labelText: 'Seleccionar cantidad de cartas',
                    border: OutlineInputBorder(),
                  ),
                  value: _amounts.contains(currentSize) ? currentSize : null,
                  items: _amounts
                      .map(
                        (size) => DropdownMenuItem(
                          value: size,
                          child: Text('$size px'),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) {
                      context.read<ConfigurationData>().setCardAmount(
                        int.parse(value),
                      );
                    }
                  },
                  validator: (value) {
                    if (value == null) return 'Seleccione una cantidad';
                    return null;
                  },
                ),
              ),
              Center(
                child: ElevatedButton(
                  onPressed: () {
                    if (_formKey.currentState?.validate() ?? false) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Configuración guardada (se guarda automáticamente al cambiar)',
                          ),
                        ),
                      );
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
