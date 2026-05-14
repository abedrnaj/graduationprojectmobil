import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:share_plus/share_plus.dart';
import 'package:provider/provider.dart';
import '../models/supplier.dart';
import '../providers/suppliers_provider.dart';
import '../theme/app_theme.dart';
import '../localization/app_localization.dart';

class SuppliersScreen extends StatefulWidget {
  const SuppliersScreen({super.key});

  @override
  State<SuppliersScreen> createState() => _SuppliersScreenState();
}

class _SuppliersScreenState extends State<SuppliersScreen> {
  String _searchQuery = '';
  bool _showFeaturedOnly = false;

  Future<void> _callSupplier(String phone) async {
    final uri = Uri.parse('tel:$phone');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  Future<void> _openMaps(String mapUrl) async {
    final uri = Uri.parse(mapUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _openWebsite(String website) async {
    final uri = Uri.parse(website);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  Future<void> _sendEmail(String email) async {
    final uri = Uri.parse('mailto:$email');
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri);
    }
  }

  void _showAddEditDialog(BuildContext context, SuppliersProvider provider, Supplier? supplier) {
    final nameController = TextEditingController(text: supplier?.name ?? '');
    final descriptionController = TextEditingController(text: supplier?.description ?? '');
    final phoneController = TextEditingController(text: supplier?.phone ?? '');
    final emailController = TextEditingController(text: supplier?.email ?? '');
    final addressController = TextEditingController(text: supplier?.address ?? '');
    final stoneTypesController = TextEditingController(text: supplier?.stoneTypes.join(', ') ?? '');
    final websiteController = TextEditingController(text: supplier?.website ?? '');
    final mapUrlController = TextEditingController(text: supplier?.mapUrl ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(supplier == null ? context.tr('add_supplier') : context.tr('edit_supplier')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: context.tr('supplier_name'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descriptionController,
                decoration: InputDecoration(
                  labelText: context.tr('supplier_description'),
                  border: OutlineInputBorder(),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: context.tr('supplier_phone'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: context.tr('supplier_email'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: context.tr('supplier_address'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: stoneTypesController,
                decoration: InputDecoration(
                  labelText: context.tr('supplier_stone_types'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: websiteController,
                decoration: InputDecoration(
                  labelText: context.tr('supplier_website'),
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: mapUrlController,
                decoration: InputDecoration(
                  labelText: context.tr('supplier_map_url'),
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () async {
              final stoneTypes = stoneTypesController.text.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList();
              final newSupplier = Supplier(
                id: supplier?.id,
                name: nameController.text,
                description: descriptionController.text,
                phone: phoneController.text,
                email: emailController.text,
                address: addressController.text,
                stoneTypes: stoneTypes,
                website: websiteController.text,
                mapUrl: mapUrlController.text,
                rating: supplier?.rating ?? 4.0,
                isFeatured: supplier?.isFeatured ?? false,
              );

              if (supplier == null) {
                await provider.addSupplier(newSupplier);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('add_success'))));
                }
              } else {
                await provider.updateSupplier(newSupplier);
                if (mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('update_success'))));
                }
              }
              Navigator.pop(context);
            },
            child: Text(context.tr('save')),
          ),
        ],
      ),
    );
  }

Future<bool?> _showDeleteDialog(BuildContext context, SuppliersProvider provider, String id, String name) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(context.tr('delete_supplier')),
        content: Text('${context.tr('confirm_delete_supplier')} "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(context.tr('cancel')),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(context.tr('delete')),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await provider.deleteSupplier(id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(context.tr('delete_success'))));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<SuppliersProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }

        final filteredSuppliers = provider.suppliers.where((supplier) {
          final matchesSearch = _searchQuery.isEmpty ||
              supplier.name.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              supplier.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              supplier.stoneTypes.any((type) => type.toLowerCase().contains(_searchQuery.toLowerCase()));
          final matchesFeatured = !_showFeaturedOnly || supplier.isFeatured;
          return matchesSearch && matchesFeatured;
        }).toList();

        final isDarkMode = Theme.of(context).brightness == Brightness.dark;

        return Scaffold(
          appBar: AppBar(
            title: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.store, color: Theme.of(context).primaryColor, size: 20),
                const SizedBox(width: 8),
                Text(context.tr('suppliers')),
              ],
            ),
            actions: [
              IconButton(
                icon: Icon(
                  _showFeaturedOnly ? Icons.star : Icons.star_border,
                  color: _showFeaturedOnly ? Colors.amber : null,
                ),
                onPressed: () {
                  setState(() {
                    _showFeaturedOnly = !_showFeaturedOnly;
                  });
                },
                tooltip: context.tr('featured'),
              ),
            ],
          ),
          body: Column(
            children: [
              // Search Bar
              Padding(
                padding: const EdgeInsets.all(16),
                child: TextField(
                  onChanged: (value) {
                    setState(() {
                      _searchQuery = value;
                    });
                  },
                  style: TextStyle(color: Theme.of(context).textTheme.bodyLarge?.color),
                  decoration: InputDecoration(
                    hintText: context.tr('search_suppliers'),
                    hintStyle: TextStyle(color: Theme.of(context).textTheme.bodyMedium?.color),
                    prefixIcon: Icon(Icons.search, color: Theme.of(context).primaryColor),
                    filled: true,
                    fillColor: isDarkMode ? AppTheme.darkGrey : AppTheme.lightGrey,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),

              // Featured Filter Chip
              if (_showFeaturedOnly)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Chip(
                        avatar: const Icon(Icons.star, color: Colors.amber, size: 18),
                        label: Text(context.tr('featured')),
                        backgroundColor: Colors.amber.withOpacity(0.2),
                        onDeleted: () {
                          setState(() {
                            _showFeaturedOnly = false;
                          });
                        },
                        deleteIcon: const Icon(Icons.close, size: 18),
                      ),
                    ],
                  ),
                ),

              // Suppliers List
              Expanded(
                child: filteredSuppliers.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.store_mall_directory,
                              size: 64,
                              color: Colors.grey.withOpacity(0.5),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              context.tr('no_suppliers'),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredSuppliers.length,
                        itemBuilder: (context, index) {
                          final supplier = filteredSuppliers[index];
                          return Dismissible(
                            key: Key(supplier.id),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              color: Colors.red,
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              child: const Icon(Icons.delete, color: Colors.white),
                            ),
                            confirmDismiss: (direction) => _showDeleteDialog(context, provider, supplier.id, supplier.name),
                            child: _buildSupplierCard(context, supplier, isDarkMode),
                          );
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: () => _showAddEditDialog(context, provider, null),
            child: const Icon(Icons.add),
            tooltip: context.tr('add_supplier'),
          ),
        );
      },
    );
  }

  Widget _buildSupplierCard(BuildContext context, Supplier supplier, bool isDarkMode) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with Featured Badge
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withOpacity(0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            ),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: Theme.of(context).primaryColor.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.store,
                    color: Theme.of(context).primaryColor,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              supplier.name,
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          if (supplier.isFeatured)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star, size: 12, color: Colors.white),
                                  SizedBox(width: 2),
                                  Text(
                                    'Featured',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          ...List.generate(5, (index) {
                            return Icon(
                              index < supplier.rating ? Icons.star : Icons.star_border,
                              color: Colors.amber,
                              size: 16,
                            );
                          }),
                          const SizedBox(width: 4),
                          Text(
                            supplier.rating.toStringAsFixed(1),
                            style: TextStyle(
                              color: Theme.of(context).primaryColor,
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                PopupMenuButton<Widget>(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: ListTile(
                        leading: const Icon(Icons.edit),
                        title: Text(context.tr('edit_supplier')),
                        onTap: () {
                          Navigator.pop(context);
                          _showAddEditDialog(context, Provider.of<SuppliersProvider>(context, listen: false), supplier);
                        },
                      ),
                    ),
                    PopupMenuItem(
                      child: ListTile(
                        leading: const Icon(Icons.delete),
                        title: Text(context.tr('delete_supplier')),
                        onTap: () {
                          Navigator.pop(context);
                          _showDeleteDialog(context, Provider.of<SuppliersProvider>(context, listen: false), supplier.id, supplier.name);
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Description
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  supplier.description,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 12),

                // Stone Types
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: supplier.stoneTypes.map((type) {
                    return Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: Theme.of(context).primaryColor.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: Theme.of(context).primaryColor.withOpacity(0.3),
                        ),
                      ),
                      child: Text(
                        type,
                        style: TextStyle(
                          color: Theme.of(context).primaryColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    );
                  }).toList(),
                ),

                const SizedBox(height: 16),

                // Contact Info
                if (supplier.address.isNotEmpty)
                  _buildContactRow(context, Icons.location_on, supplier.address, () => _openMaps(supplier.mapUrl)),
                if (supplier.phone.isNotEmpty)
                  _buildContactRow(context, Icons.phone, supplier.phone, () => _callSupplier(supplier.phone)),
                if (supplier.email.isNotEmpty)
                  _buildContactRow(context, Icons.email, supplier.email, () => _sendEmail(supplier.email)),

                const SizedBox(height: 16),

                // Action Buttons
                Row(
                  children: [
                    if (supplier.phone.isNotEmpty)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _callSupplier(supplier.phone),
                          icon: const Icon(Icons.phone, size: 18),
                          label: Text(context.tr('call')),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.green,
                            side: const BorderSide(color: Colors.green),
                          ),
                        ),
                      ),
                    if (supplier.phone.isNotEmpty && supplier.mapUrl.isNotEmpty) const SizedBox(width: 8),
                    if (supplier.mapUrl.isNotEmpty)
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _openMaps(supplier.mapUrl),
                          icon: const Icon(Icons.map, size: 18),
                          label: Text(context.tr('open_maps')),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.blue,
                            side: const BorderSide(color: Colors.blue),
                          ),
                        ),
                      ),
                    if (supplier.website.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      IconButton(
                        onPressed: () => _openWebsite(supplier.website),
                        icon: const Icon(Icons.language),
                        color: Theme.of(context).primaryColor,
                        tooltip: context.tr('visit_website'),
                      ),
                    ],
                    IconButton(
                      onPressed: () {
                        Share.share(
                          '${supplier.name}\n'
                          '${supplier.description}\n'
                          '${context.tr('phone')}: ${supplier.phone}\n'
                          '${context.tr('address')}: ${supplier.address}',
                        );
                      },
                      icon: const Icon(Icons.share),
                      color: Theme.of(context).primaryColor,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContactRow(BuildContext context, IconData icon, String text, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, size: 20, color: Theme.of(context).primaryColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                text,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).primaryColor,
                ),
              ),
            ),
            Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey.withOpacity(0.5)),
          ],
        ),
      ),
    );
  }
}
