abstract final class UserRoles {
  static const customer = 'customer';
  static const admin = 'admin';
  static const mechanic = 'mechanic';
  static const customerService = 'customer_service';
  static const roadsideWorker = 'roadside_worker';

  static String normalize(Object? role) {
    if (role == 'roadside-worker' || role == '/roadside-worker') {
      return roadsideWorker;
    }

    return switch (role) {
      customer => customer,
      admin => admin,
      mechanic => mechanic,
      customerService => customerService,
      roadsideWorker => roadsideWorker,
      _ => customer,
    };
  }

  static String homeRouteFor(Object? role) {
    return switch (normalize(role)) {
      admin => '/admin',
      mechanic => '/tech',
      customerService => '/customer_service',
      roadsideWorker => '/roadside-worker',
      _ => '/customer',
    };
  }
}
