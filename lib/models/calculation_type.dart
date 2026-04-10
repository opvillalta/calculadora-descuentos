// lib/models/calculation_type.dart

import 'package:flutter/material.dart';

enum CalculationType {
  discount('Descuento', 'Calcular descuentos sobre productos', Icons.discount, 'assets/images/logo.png'),
  tax('Precio + Impuesto', 'Calcular precio final con impuestos', Icons.receipt, 'assets/images/logo.png');

  const CalculationType(this.title, this.description, this.icon, this.imagePath);

  final String title;
  final String description;
  final IconData icon;
  final String imagePath;
}
