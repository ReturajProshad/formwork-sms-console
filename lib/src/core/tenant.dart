class Tenant {
  final String id;
  final String name;

  const Tenant({required this.id, required this.name});

  static const Tenant defaultTenant = Tenant(
    id: '9f1c2d3e-4a5b-6c7d-8e9f-0a1b2c3d4e5f',
    name: 'Default Tenant',
  );

  Map<String, String> get headers => {
        'X-Tenant-Id': id,
      };
}
