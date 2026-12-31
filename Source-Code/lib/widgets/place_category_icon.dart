import 'package:material_ui/material_ui.dart';

IconData placeCategoryIcon(String category) {
  return switch (category) {
    'Medical' => Icons.medical_services_outlined,
    'Police' => Icons.local_police_outlined,
    'Police booths' => Icons.local_police_outlined,
    'Fire & rescue' => Icons.local_fire_department_outlined,
    'Pharmacy' => Icons.medication_outlined,
    'Help desks' => Icons.support_agent_outlined,
    'Shelter' => Icons.home_work_outlined,
    'Transport' => Icons.directions_transit_outlined,
    'Well-lit public places' => Icons.lightbulb_outline_rounded,
    _ => Icons.place_outlined,
  };
}
