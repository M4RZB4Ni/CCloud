import 'package:ccloud_client/core/presentation/theme/app_spacing.dart';
import 'package:ccloud_client/core/presentation/widgets/content_frame.dart';
import 'package:ccloud_client/features/catalog/presentation/cubits/catalog_cubit.dart';
import 'package:ccloud_client/features/catalog/presentation/pages/catalog_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key, required this.createCatalogCubit});

  final CatalogCubit Function()? createCatalogCubit;

  @override
  Widget build(BuildContext context) {
    final create = createCatalogCubit;
    if (create != null) {
      return BlocProvider(
        create: (_) => create()..load(),
        child: const CatalogPage(),
      );
    }

    final theme = Theme.of(context);
    return ContentFrame(
      child: Center(
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.cloud_rounded,
                size: 52,
                color: theme.colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.gap),
              Text('CCloud', style: theme.textTheme.displaySmall),
            ],
          ),
        ),
      ),
    );
  }
}
