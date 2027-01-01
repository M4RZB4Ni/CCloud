import 'package:ccloud_client/core/presentation/widgets/content_frame.dart';
import 'package:ccloud_client/core/presentation/widgets/failure_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/catalog_cubit.dart';
import '../cubits/catalog_state.dart';

class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key});

  @override
  Widget build(BuildContext context) {
    return ContentFrame(
      child: BlocBuilder<CatalogCubit, CatalogState>(
        builder: (context, state) => switch (state) {
          CatalogInitial() ||
          CatalogLoading() => const Center(child: CircularProgressIndicator()),
          CatalogEmpty() => const Center(child: Text('No titles available.')),
          CatalogReady(:final items) => ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, index) =>
                ListTile(title: Text(items[index].title)),
          ),
          CatalogFailure(:final failure) => FailureView(
            failure: failure,
            onRetry: context.read<CatalogCubit>().load,
          ),
        },
      ),
    );
  }
}
