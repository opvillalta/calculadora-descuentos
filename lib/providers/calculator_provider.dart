import 'package:flutter/material.dart';
import '../models/calculation_type.dart';

// Clase que maneja el estado y la lógica de la calculadora.
// Usamos ChangeNotifier para notificar a la UI cuando los datos cambian.
class CalculatorProvider with ChangeNotifier {
  // Controladores para los campos de texto del precio y el descuento/impuesto.
  final TextEditingController priceController = TextEditingController();
  final TextEditingController percentageController = TextEditingController();

  // Variables para almacenar los resultados del cálculo.
  double _finalPrice = 0.0;
  double _amountCalculated = 0.0; // Puede ser descuento o impuesto
  bool _showResults = false; // Controla si se muestran los resultados.
  CalculationType _calculationType = CalculationType.discount;

  // Getters públicos para que la UI pueda acceder a los valores de forma segura.
  double get finalPrice => _finalPrice;
  double get amountCalculated => _amountCalculated;
  bool get showResults => _showResults;
  CalculationType get calculationType => _calculationType;

  // Función para establecer el tipo de cálculo
  void setCalculationType(CalculationType type) {
    _calculationType = type;
    reset(); // Limpiamos los datos al cambiar el tipo
    print('Tipo de cálculo configurado: ${type.title}'); // Debug log
    notifyListeners();
  }

  // Función principal para realizar el cálculo según el tipo seleccionado.
  void calculate() {
    // Obtenemos los valores de los controladores y los convertimos a double.
    // Si el campo está vacío, usamos 0.0 como valor por defecto.
    final double price = double.tryParse(priceController.text) ?? 0.0;
    final double percentage = double.tryParse(percentageController.text) ?? 0.0;

    // Validamos que los valores no sean negativos.
    if (price > 0 && percentage >= 0) {
      // Realizamos el cálculo según el tipo.
      switch (_calculationType) {
        case CalculationType.discount:
          _amountCalculated = (price * percentage) / 100;
          _finalPrice = price - _amountCalculated;
          print('Cálculo de descuento: Precio=$price, Descuento=$percentage%, Final=$_finalPrice');
          break;
        case CalculationType.tax:
          _amountCalculated = (price * percentage) / 100;
          _finalPrice = price + _amountCalculated;
          print('Cálculo de impuesto: Precio=$price, Impuesto=$percentage%, Final=$_finalPrice');
          break;
      }
      _showResults = true; // Marcamos que los resultados deben mostrarse.
    } else {
      // Si los datos son inválidos, ocultamos los resultados.
      _showResults = false;
    }

    // Notificamos a todos los widgets que están "escuchando" a este provider
    // para que se reconstruyan con los nuevos datos.
    notifyListeners();
  }

  // Función para reiniciar todos los valores a su estado inicial.
  void reset() {
    priceController.clear();
    percentageController.clear();
    _finalPrice = 0.0;
    _amountCalculated = 0.0;
    _showResults = false;

    // Notificamos a la UI para que se actualice.
    notifyListeners();
  }

  // Liberamos los recursos (controladores) cuando el provider ya no se necesite.
  @override
  void dispose() {
    priceController.dispose();
    percentageController.dispose();
    super.dispose();
  }
}