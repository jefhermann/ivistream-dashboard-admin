import 'package:material_ui/material_ui.dart';

import 'package:ivistream_dashboard_admin/src/app/theme/theme.dart';
import 'package:ivistream_dashboard_admin/src/features/producers/data/data.dart';
import 'package:ivistream_dashboard_admin/src/shared/shared.dart';

/// Logo du producteur (ou initiales).
class ProducerLogo extends StatelessWidget {
  const ProducerLogo({super.key, required this.producer, this.size = 40});

  final AdminProducerModel producer;
  final double size;

  @override
  Widget build(BuildContext context) => AppAvatar(
    name: producer.name.or('?'),
    imageUrl: producer.logoUrl,
    size: size,
    square: true,
    color: AppColors.success,
  );
}
