import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

const List<String> kPeruDistricts = [
  // Lima Metropolitana (43 distritos)
  'Ancón',
  'Ate',
  'Barranco',
  'Breña',
  'Carabayllo',
  'Chaclacayo',
  'Chorrillos',
  'Cieneguilla',
  'Comas',
  'El Agustino',
  'Independencia',
  'Jesús María',
  'La Molina',
  'La Victoria',
  'Lima',
  'Lince',
  'Los Olivos',
  'Lurigancho',
  'Lurín',
  'Magdalena del Mar',
  'Miraflores',
  'Pachacámac',
  'Pucusana',
  'Pueblo Libre',
  'Puente Piedra',
  'Punta Hermosa',
  'Punta Negra',
  'Rímac',
  'San Bartolo',
  'San Borja',
  'San Isidro',
  'San Juan de Lurigancho',
  'San Juan de Miraflores',
  'San Luis',
  'San Martín de Porres',
  'San Miguel',
  'Santa Anita',
  'Santa María del Mar',
  'Santa Rosa',
  'Santiago de Surco',
  'Surquillo',
  'Villa El Salvador',
  'Villa María del Triunfo',
  // Callao (7 distritos)
  'Bellavista',
  'Callao',
  'Carmen de la Legua Reynoso',
  'La Perla',
  'La Punta',
  'Mi Perú',
  'Ventanilla',
  // Principales ciudades y capitales regionales del Perú
  'Abancay',
  'Arequipa',
  'Ayacucho',
  'Cajamarca',
  'Cayma (Arequipa)',
  'Cerro Colorado (Arequipa)',
  'Chachapoyas',
  'Chiclayo',
  'Chimbote',
  'Chincha Alta',
  'Cusco',
  'Huacho',
  'Huancavelica',
  'Huancayo',
  'Huánuco',
  'Huaraz',
  'Ica',
  'Ilo',
  'Iquitos',
  'Juliaca',
  'Moquegua',
  'Moyobamba',
  'Piura',
  'Pucallpa',
  'Puerto Maldonado',
  'Puno',
  'San Sebastián (Cusco)',
  'Sullana',
  'Tacna',
  'Tarapoto',
  'Trujillo',
  'Tumbes',
  'Víctor Larco Herrera (Trujillo)',
  'Wanchaq (Cusco)',
  'Yanahuara (Arequipa)',
];

class PeruDistrictPickerField extends StatelessWidget {
  final String value;
  final String label;
  final String searchPlaceholder;
  final ValueChanged<String> onChanged;

  const PeruDistrictPickerField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label = 'Distrito (Perú)',
    this.searchPlaceholder = 'Buscar distrito del Perú...',
  });

  Future<void> _openPicker(BuildContext context) async {
    String query = '';
    final selected = await showDialog<String>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) {
          final filtered = query.trim().isEmpty
              ? kPeruDistricts
              : kPeruDistricts
                  .where(
                    (d) => d.toLowerCase().contains(query.trim().toLowerCase()),
                  )
                  .toList();

          return AlertDialog(
            title: Text(label),
            content: SizedBox(
              width: double.maxFinite,
              height: 360,
              child: Column(
                children: [
                  TextField(
                    autofocus: false,
                    decoration: InputDecoration(
                      hintText: searchPlaceholder,
                      prefixIcon: const Icon(CupertinoIcons.search, size: 18),
                    ),
                    onChanged: (v) => setModalState(() => query = v),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: filtered.isEmpty
                        ? const Center(child: Text('Sin coincidencias'))
                        : ListView.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const Divider(height: 1),
                            itemBuilder: (_, idx) {
                              final item = filtered[idx];
                              final isSelected =
                                  item.toLowerCase() == value.toLowerCase();
                              return ListTile(
                                dense: true,
                                title: Text(item),
                                trailing: isSelected
                                    ? Icon(
                                        CupertinoIcons.check_mark,
                                        size: 16,
                                        color: Theme.of(context)
                                            .colorScheme
                                            .primary,
                                      )
                                    : null,
                                onTap: () => Navigator.of(ctx).pop(item),
                              );
                            },
                          ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(ctx).pop(),
                child: const Text('Cerrar'),
              ),
            ],
          );
        },
      ),
    );
    if (selected != null && selected.isNotEmpty) {
      onChanged(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => _openPicker(context),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: const Icon(CupertinoIcons.chevron_down, size: 16),
        ),
        child: Text(
          value.isNotEmpty ? value : 'Miraflores',
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
