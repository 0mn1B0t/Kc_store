// dart format width=80
// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'app_router.dart';

/// generated route for
/// [AddEditProductScreen]
class AddEditProductRoute extends PageRouteInfo<AddEditProductRouteArgs> {
  AddEditProductRoute({
    Key? key,
    String? productId,
    List<PageRouteInfo>? children,
  }) : super(
          AddEditProductRoute.name,
          args: AddEditProductRouteArgs(key: key, productId: productId),
          initialChildren: children,
        );

  static const String name = 'AddEditProductRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final args = data.argsAs<AddEditProductRouteArgs>(
        orElse: () => const AddEditProductRouteArgs(),
      );
      return AddEditProductScreen(key: args.key, productId: args.productId);
    },
  );
}

class AddEditProductRouteArgs {
  const AddEditProductRouteArgs({this.key, this.productId});

  final Key? key;

  final String? productId;

  @override
  String toString() {
    return 'AddEditProductRouteArgs{key: $key, productId: $productId}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! AddEditProductRouteArgs) return false;
    return key == other.key && productId == other.productId;
  }

  @override
  int get hashCode => key.hashCode ^ productId.hashCode;
}

/// generated route for
/// [DashboardScreen]
class DashboardRoute extends PageRouteInfo<void> {
  const DashboardRoute({List<PageRouteInfo>? children})
      : super(DashboardRoute.name, initialChildren: children);

  static const String name = 'DashboardRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const DashboardScreen();
    },
  );
}

/// generated route for
/// [InventoryScreen]
class InventoryRoute extends PageRouteInfo<void> {
  const InventoryRoute({List<PageRouteInfo>? children})
      : super(InventoryRoute.name, initialChildren: children);

  static const String name = 'InventoryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const InventoryScreen();
    },
  );
}

/// generated route for
/// [NewSaleScreen]
class NewSaleRoute extends PageRouteInfo<void> {
  const NewSaleRoute({List<PageRouteInfo>? children})
      : super(NewSaleRoute.name, initialChildren: children);

  static const String name = 'NewSaleRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const NewSaleScreen();
    },
  );
}

/// generated route for
/// [ReceiptScreen]
class ReceiptRoute extends PageRouteInfo<ReceiptRouteArgs> {
  ReceiptRoute({
    Key? key,
    required String saleId,
    Sale? sale,
    List<PageRouteInfo>? children,
  }) : super(
          ReceiptRoute.name,
          args: ReceiptRouteArgs(key: key, saleId: saleId, sale: sale),
          rawPathParams: {'saleId': saleId},
          initialChildren: children,
        );

  static const String name = 'ReceiptRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<ReceiptRouteArgs>(
        orElse: () => ReceiptRouteArgs(saleId: pathParams.getString('saleId')),
      );
      return ReceiptScreen(key: args.key, saleId: args.saleId, sale: args.sale);
    },
  );
}

class ReceiptRouteArgs {
  const ReceiptRouteArgs({this.key, required this.saleId, this.sale});

  final Key? key;

  final String saleId;

  final Sale? sale;

  @override
  String toString() {
    return 'ReceiptRouteArgs{key: $key, saleId: $saleId, sale: $sale}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! ReceiptRouteArgs) return false;
    return key == other.key && saleId == other.saleId && sale == other.sale;
  }

  @override
  int get hashCode => key.hashCode ^ saleId.hashCode ^ sale.hashCode;
}

/// generated route for
/// [ReportsScreen]
class ReportsRoute extends PageRouteInfo<void> {
  const ReportsRoute({List<PageRouteInfo>? children})
      : super(ReportsRoute.name, initialChildren: children);

  static const String name = 'ReportsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ReportsScreen();
    },
  );
}

/// generated route for
/// [SaleDetailScreen]
class SaleDetailRoute extends PageRouteInfo<SaleDetailRouteArgs> {
  SaleDetailRoute({
    Key? key,
    required String saleId,
    Sale? sale,
    List<PageRouteInfo>? children,
  }) : super(
          SaleDetailRoute.name,
          args: SaleDetailRouteArgs(key: key, saleId: saleId, sale: sale),
          rawPathParams: {'saleId': saleId},
          initialChildren: children,
        );

  static const String name = 'SaleDetailRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      final pathParams = data.inheritedPathParams;
      final args = data.argsAs<SaleDetailRouteArgs>(
        orElse: () =>
            SaleDetailRouteArgs(saleId: pathParams.getString('saleId')),
      );
      return SaleDetailScreen(
        key: args.key,
        saleId: args.saleId,
        sale: args.sale,
      );
    },
  );
}

class SaleDetailRouteArgs {
  const SaleDetailRouteArgs({this.key, required this.saleId, this.sale});

  final Key? key;

  final String saleId;

  final Sale? sale;

  @override
  String toString() {
    return 'SaleDetailRouteArgs{key: $key, saleId: $saleId, sale: $sale}';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    if (other is! SaleDetailRouteArgs) return false;
    return key == other.key && saleId == other.saleId && sale == other.sale;
  }

  @override
  int get hashCode => key.hashCode ^ saleId.hashCode ^ sale.hashCode;
}

/// generated route for
/// [SalesHistoryScreen]
class SalesHistoryRoute extends PageRouteInfo<void> {
  const SalesHistoryRoute({List<PageRouteInfo>? children})
      : super(SalesHistoryRoute.name, initialChildren: children);

  static const String name = 'SalesHistoryRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SalesHistoryScreen();
    },
  );
}

/// generated route for
/// [SettingsScreen]
class SettingsRoute extends PageRouteInfo<void> {
  const SettingsRoute({List<PageRouteInfo>? children})
      : super(SettingsRoute.name, initialChildren: children);

  static const String name = 'SettingsRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const SettingsScreen();
    },
  );
}

/// generated route for
/// [ShellScreen]
class ShellRoute extends PageRouteInfo<void> {
  const ShellRoute({List<PageRouteInfo>? children})
      : super(ShellRoute.name, initialChildren: children);

  static const String name = 'ShellRoute';

  static PageInfo page = PageInfo(
    name,
    builder: (data) {
      return const ShellScreen();
    },
  );
}
