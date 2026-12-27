import 'package:flutter/material.dart';
import '../logic/unit_converter.dart';

class ConverterTab extends StatefulWidget {
  const ConverterTab({super.key});
  @override
  State<ConverterTab> createState() => _ConverterTabState();
}

class _ConverterTabState extends State<ConverterTab>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;
  final _form = GlobalKey<FormState>();
  final _value = TextEditingController();
  UnitCategory _category = UnitCategory.temperature;
  String _from = '°C';
  String _to = '°F';
  double? _result;

  @override
  void dispose() {
    _value.dispose();
    super.dispose();
  }

  void _calculate() {
    if (!_form.currentState!.validate()) {
      setState(() => _result = null);
      return;
    }
    final result = UnitConverter.convert(
      _category,
      double.parse(_value.text.trim()),
      _from,
      _to,
    );
    setState(() => _result = result);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 680),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Everyday conversions',
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                const Text(
                  'Temperature, length and weight. One simple workspace.',
                ),
                const SizedBox(height: 24),
                Card(
                  margin: EdgeInsets.zero,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      children: [
                        DropdownButtonFormField<UnitCategory>(
                          key: const Key('category'),
                          initialValue: _category,
                          isExpanded: true,
                          decoration: const InputDecoration(
                            labelText: 'Measurement',
                          ),
                          items: [
                            for (final category in UnitCategory.values)
                              DropdownMenuItem(
                                value: category,
                                child: Text(category.label),
                              ),
                          ],
                          onChanged: (category) {
                            if (category == null) return;
                            setState(() {
                              _category = category;
                              _from = category.units.first;
                              _to = category.units[1];
                              _result = null;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        Row(
                          children: [
                            Expanded(
                              child: _unitDropdown(
                                'From',
                                _from,
                                (unit) => _from = unit,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.symmetric(horizontal: 12),
                              child: Icon(Icons.arrow_forward),
                            ),
                            Expanded(
                              child: _unitDropdown(
                                'To',
                                _to,
                                (unit) => _to = unit,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          key: const Key('conversion-value'),
                          controller: _value,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                            signed: true,
                          ),
                          decoration: InputDecoration(
                            labelText: 'Value ($_from)',
                            hintText: 'Enter a number',
                            errorMaxLines: 3,
                          ),
                          validator: (value) =>
                              UnitConverter.validate(value, _category),
                          onChanged: (_) => setState(() => _result = null),
                          onFieldSubmitted: (_) => _calculate(),
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            key: const Key('convert'),
                            onPressed: _calculate,
                            icon: const Icon(Icons.calculate_outlined),
                            label: const Text('Convert'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('RESULT', style: theme.textTheme.labelLarge),
                      const SizedBox(height: 12),
                      SelectableText(
                        _result == null
                            ? 'Ready when you are'
                            : !_result!.isFinite
                            ? 'Result exceeds the supported range.'
                            : '${_result!.toStringAsFixed(4)} $_to',
                        key: const Key('conversion-result'),
                        style: theme.textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Negative and zero temperatures are valid. Length and weight must be positive.',
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _unitDropdown(
    String label,
    String selected,
    ValueChanged<String> update,
  ) => DropdownButtonFormField<String>(
    key: ValueKey('$label-${_category.name}'),
    initialValue: selected,
    isExpanded: true,
    decoration: InputDecoration(labelText: label),
    items: [
      for (final unit in _category.units)
        DropdownMenuItem(value: unit, child: Text(unit)),
    ],
    onChanged: (unit) {
      if (unit != null) {
        setState(() {
          update(unit);
          _result = null;
        });
      }
    },
  );
}
