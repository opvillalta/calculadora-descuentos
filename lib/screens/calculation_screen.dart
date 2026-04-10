import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../providers/calculator_provider.dart';
import '../models/calculation_type.dart';

// Formateador personalizado que permite números positivos y decimales (0.4)
class PositiveNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    // Si el campo está vacío, permitir
    if (newValue.text.isEmpty) {
      return newValue;
    }

    final text = newValue.text;

    // Permitir solo números y un punto decimal
    final regex = RegExp(r'^\d*\.?\d*$');
    if (!regex.hasMatch(text)) {
      return oldValue;
    }

    // No permitir múltiples puntos decimales
    if (text.split('.').length > 2) {
      return oldValue;
    }

    // Validar que no haya ceros a la izquierda innecesarios
    // Permitir: "0", "0.", "0.x" (donde x son dígitos)
    // No permitir: "04", "05", "001", etc.
    if (text.startsWith('0') && text.length > 1) {
      // Si empieza con 0 y el siguiente carácter no es punto, no permitir
      if (text[1] != '.') {
        return oldValue;
      }
    }

    // Si hay múltiples ceros al inicio (como "00", "000"), no permitir
    if (RegExp(r'^0{2,}').hasMatch(text) && !text.startsWith('0.')) {
      return oldValue;
    }

    return newValue;
  }
}

class CalculationScreen extends StatefulWidget {
  const CalculationScreen({Key? key}) : super(key: key);

  @override
  State<CalculationScreen> createState() => _CalculationScreenState();
}

class _CalculationScreenState extends State<CalculationScreen>
    with TickerProviderStateMixin {
  final _formKey = GlobalKey<FormState>();
  late AnimationController _fadeController;
  late AnimationController _slideController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    
    // Configurar el tipo de cálculo si se pasan argumentos
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is CalculationType) {
        final provider = context.read<CalculatorProvider>();
        provider.setCalculationType(args);
      }
    });
    
    _fadeController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _slideController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _fadeController,
      curve: Curves.easeInOut,
    ));
    
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.3),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _slideController,
      curve: Curves.easeOutBack,
    ));
    
    _fadeController.forward();
    _slideController.forward();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _slideController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final calculatorProvider = context.watch<CalculatorProvider>();
    final calculationType = calculatorProvider.calculationType;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF667eea),
              Color(0xFF764ba2),
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              _buildHeader(calculationType),
              Expanded(
                child: _buildMainContent(calculatorProvider, calculationType),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(CalculationType calculationType) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.pop(context),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.2),
                borderRadius: BorderRadius.circular(16),
              ),
              child: const Icon(
                Icons.arrow_back,
                color: Colors.white,
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 16),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Image.asset(
              'assets/images/logo.png',
              width: 28,
              height: 28,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Calculadora de',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                Text(
                  calculationType.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainContent(CalculatorProvider provider, CalculationType calculationType) {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFFF8F9FF),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(32),
          topRight: Radius.circular(32),
        ),
      ),
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24.0, 24.0, 24.0, 40.0),
            child: Form(
              key: _formKey,
              child: Column(
                children: [
                  const SizedBox(height: 20),
                  _buildInputFields(provider, calculationType),
                  const SizedBox(height: 32),
                  _buildButtons(provider, calculationType),
                  const SizedBox(height: 32),
                  _buildResults(provider, calculationType),
                  const SizedBox(height: 20), // Espacio adicional al final
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputFields(CalculatorProvider provider, CalculationType calculationType) {
    return Column(
      children: [
        _buildPriceTextField(provider),
        const SizedBox(height: 20),
        _buildPercentageTextField(provider, calculationType),
      ],
    );
  }

  TextFormField _buildPriceTextField(CalculatorProvider provider) {
    return TextFormField(
      controller: provider.priceController,
      inputFormatters: [
        PositiveNumberFormatter(),
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      decoration: InputDecoration(
        labelText: 'Precio del Producto',
        hintText: 'Ej: 150.00',
        prefixIcon: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.deepPurple.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            Icons.attach_money,
            color: Colors.deepPurple.shade600,
            size: 20,
          ),
        ),
        suffixText: '\$',
        suffixStyle: TextStyle(
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w600,
        ),
      ),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Por favor, ingrese un precio.';
        }
        // Validar que no tenga ceros a la izquierda innecesarios (excepto 0 o 0.x)
        if (value.length > 1 && value.startsWith('0') && value[1] != '.') {
          return 'No se permiten ceros a la izquierda.';
        }
        final parsedValue = double.tryParse(value);
        if (parsedValue == null || parsedValue <= 0) {
          return 'Por favor, ingrese un precio válido y mayor a cero.';
        }
        return null;
      },
    );
  }

  TextFormField _buildPercentageTextField(CalculatorProvider provider, CalculationType calculationType) {
    final isDiscount = calculationType == CalculationType.discount;
    final labelText = isDiscount ? 'Porcentaje de Descuento' : 'Porcentaje de Impuesto';
    final hintText = isDiscount ? 'Ej: 25' : 'Ej: 16';
    final icon = isDiscount ? Icons.discount : Icons.receipt;
    final iconColor = isDiscount ? Colors.orange : Colors.blue;

    return TextFormField(
      controller: provider.percentageController,
      inputFormatters: [
        PositiveNumberFormatter(),
        FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
      ],
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText,
        prefixIcon: Container(
          margin: const EdgeInsets.all(8),
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.shade100,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: iconColor.shade600,
            size: 20,
          ),
        ),
        suffixText: '%',
        suffixStyle: TextStyle(
          color: Colors.grey.shade600,
          fontWeight: FontWeight.w600,
        ),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Por favor, ingrese un porcentaje.';
        }
        // Validar que no tenga ceros a la izquierda innecesarios (excepto 0 o 0.x)
        if (value.length > 1 && value.startsWith('0') && value[1] != '.') {
          return 'No se permiten ceros a la izquierda.';
        }
        final parsedValue = double.tryParse(value);
        if (parsedValue == null || parsedValue < 0) {
          return 'Por favor, ingrese un porcentaje válido (0 o más).';
        }
        return null;
      },
    );
  }

  Widget _buildButtons(CalculatorProvider provider, CalculationType calculationType) {
    if (!provider.showResults) {
      return _buildCalculateButton(provider, calculationType);
    } else {
      return Row(
        children: [
          Expanded(
            child: _buildCalculateButton(provider, calculationType),
          ),
          const SizedBox(width: 16),
          SizedBox(
            width: 60,
            child: _buildResetButton(provider),
          ),
        ],
      );
    }
  }

  Widget _buildCalculateButton(CalculatorProvider provider, CalculationType calculationType) {
    final isDiscount = calculationType == CalculationType.discount;
    final buttonText = provider.showResults 
        ? 'Recalcular' 
        : (isDiscount ? 'Calcular' : 'Calcular');

    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: isDiscount 
              ? [Colors.deepPurple.shade400, Colors.deepPurple.shade600]
              : [Colors.blue.shade400, Colors.blue.shade600],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: (isDiscount ? Colors.deepPurple : Colors.blue).withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {
          FocusScope.of(context).unfocus();
          if (_formKey.currentState?.validate() ?? false) {
            provider.calculate();
            _slideController.reset();
            _slideController.forward();
          }
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.calculate, color: Colors.white, size: 24),
            const SizedBox(width: 12),
            Text(
              buttonText,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResetButton(CalculatorProvider provider) {
    return Container(
      width: double.infinity,
      height: 56,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.shade300, width: 2),
        boxShadow: [
          BoxShadow(
            color: Colors.orange.withOpacity(0.1),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.transparent,
          shadowColor: Colors.transparent,
          padding: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        onPressed: () {
          provider.reset();
          _slideController.reset();
          _slideController.forward();
        },
        child: Center(
          child: Icon(
            Icons.refresh,
            color: Colors.orange.shade600,
            size: 28,
          ),
        ),
      ),
    );
  }

  Widget _buildResults(CalculatorProvider provider, CalculationType calculationType) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 500),
      child: provider.showResults
          ? _buildResultsCard(provider, calculationType)
          : const SizedBox.shrink(),
    );
  }

  Widget _buildResultsCard(CalculatorProvider provider, CalculationType calculationType) {
    final isDiscount = calculationType == CalculationType.discount;
    
    return Container(
      key: const ValueKey('results'),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Colors.white,
            Colors.grey.shade50,
          ],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 30,
            offset: const Offset(0, 15),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: (isDiscount ? Colors.deepPurple : Colors.blue).shade100,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Icon(
                    Icons.analytics_outlined,
                    color: (isDiscount ? Colors.deepPurple : Colors.blue).shade600,
                    size: 24,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Text(
                    isDiscount ? 'Detalles del descuento' : 'Detalles del impuesto',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3748),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),
            _buildResultRow(
              'Precio Original:',
              '\$${(double.tryParse(provider.priceController.text) ?? 0.0).toStringAsFixed(2)}',
              Colors.grey.shade700,
              Icons.price_check,
            ),
            const SizedBox(height: 16),
            _buildResultRow(
              isDiscount ? 'Descuento Aplicado:' : 'Impuesto Aplicado:',
              '${provider.percentageController.text}%',
              isDiscount ? Colors.orange.shade600 : Colors.blue.shade600,
              isDiscount ? Icons.discount : Icons.receipt,
            ),
            const SizedBox(height: 16),
            _buildResultRow(
              isDiscount ? 'Ahorro Total:' : 'Impuesto Total:',
              '${isDiscount ? '-' : '+'}\$${provider.amountCalculated.toStringAsFixed(2)}',
              isDiscount ? Colors.red.shade600 : Colors.blue.shade600,
              isDiscount ? Icons.savings : Icons.account_balance,
            ),
            const Divider(height: 32, thickness: 1),
            _buildResultRow(
              'Precio Final:',
              '\$${provider.finalPrice.toStringAsFixed(2)}',
              Colors.green.shade600,
              Icons.payments,
              isHighlighted: true,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildResultRow(String label, String value, Color valueColor, IconData icon, {bool isHighlighted = false}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isHighlighted ? valueColor.withOpacity(0.1) : Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        border: isHighlighted ? Border.all(color: valueColor.withOpacity(0.3), width: 2) : null,
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: valueColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: valueColor, size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 16,
                color: Colors.grey.shade700,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: isHighlighted ? 24 : 20,
              fontWeight: FontWeight.bold,
              color: valueColor,
            ),
          ),
        ],
      ),
    );
  }
}
