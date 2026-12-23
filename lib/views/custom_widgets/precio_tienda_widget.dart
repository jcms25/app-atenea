import 'package:colegia_atenea/utils/app_colors.dart';
import 'package:colegia_atenea/utils/app_constants.dart';
import 'package:colegia_atenea/utils/app_textstyle.dart';
import 'package:flutter/material.dart';

/// Precio de un producto de la Tienda.
/// Si el precio actual es menor que el original (oferta o precio empresa) muestra
/// el original tachado y el precio actual. La etiqueta "(Empresa)" solo sale cuando
/// el servidor indica que el precio actual es precio empresa.
class PrecioTiendaWidget extends StatelessWidget {
  final String? regularPrice;
  final String? price;
  final bool esPrecioEmpresa;
  final TextStyle style;

  const PrecioTiendaWidget({
    super.key,
    required this.regularPrice,
    required this.price,
    required this.style,
    this.esPrecioEmpresa = false,
  });

  @override
  Widget build(BuildContext context) {
    final double regular = double.tryParse(regularPrice ?? '') ?? 0;
    final double actual = double.tryParse(price ?? '') ?? 0;

    if (actual > 0 && actual < regular) {
      return Wrap(
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 6,
        children: [
          Text(
            AppConstants.formatPrice(regular),
            style: style.copyWith(
                decoration: TextDecoration.lineThrough, color: Colors.grey),
          ),
          Text(AppConstants.formatPrice(actual), style: style),
          if (esPrecioEmpresa)
            Text(
              '(Empresa)',
              style: AppTextStyle.getOutfit500(
                  textSize: 13, textColor: AppColors.primary),
            ),
        ],
      );
    }
    return Text(AppConstants.formatPrice(actual > 0 ? actual : regular),
        style: style);
  }
}
