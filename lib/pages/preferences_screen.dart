import 'package:flutter/material.dart';
import 'package:witchcraft/providers/configuration_data.dart';
import 'package:provider/provider.dart';
import 'package:witchcraft/themes/esoteric_theme.dart'; // importa tu tema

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
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: scheme.surface.withOpacity(0.8),
        title: const Text(
          'Configuración',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              scheme.surface,
              scheme.surface.withOpacity(0.95),
              scheme.surface.withOpacity(0.9),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16.0),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: scheme.surface.withOpacity(0.4),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: DropdownButtonFormField<String>(
                      dropdownColor: scheme.surface,
                      decoration: InputDecoration(
                        labelText: 'Cantidad de cartas',
                        labelStyle: TextStyle(color: scheme.onSurface),
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.transparent,
                      ),
                      value: _amounts.contains(currentSize)
                          ? currentSize
                          : null,
                      items: _amounts
                          .map(
                            (size) => DropdownMenuItem(
                              value: size,
                              child: Text(
                                size,
                                style: TextStyle(color: scheme.onSurface),
                              ),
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
                      style: TextStyle(color: scheme.onSurface),
                      iconEnabledColor: scheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 24),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: scheme.secondary,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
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
                    child: Text(
                      'Guardar',
                      style: TextStyle(fontSize: 18, color: scheme.onSecondary),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
