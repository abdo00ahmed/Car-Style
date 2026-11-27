import 'package:flutter/material.dart';
import 'package:motory_project/core/constant/app_theme.dart';
import 'package:shared_preferences/shared_preferences.dart';

class VehicleSelectionScreen extends StatefulWidget {
  const VehicleSelectionScreen({super.key});

  @override
  State<VehicleSelectionScreen> createState() => _VehicleSelectionScreenState();
}

class _VehicleSelectionScreenState extends State<VehicleSelectionScreen> {
  String selectedCategory = 'Sedan';
  String? selectedBrand;
  String? selectedModel;

  // Previous saved vehicle, if any, to display initially
  String? savedVehicleString;

  final List<String> categories = ['Sedan', 'SUV', 'Pickup', 'Motorcycle'];

  final Map<String, List<String>> categoryBrands = {
    'Sedan': [
      'Toyota',
      'Honda',
      'Nissan',
      'Hyundai',
      'Kia',
      'BMW',
      'Mercedes-Benz',
      'Audi',
      'Chevrolet',
      'Ford',
    ],
    'SUV': [
      'Toyota',
      'Honda',
      'Nissan',
      'Hyundai',
      'Kia',
      'Ford',
      'Chevrolet',
      'Jeep',
      'BMW',
      'Mercedes-Benz',
    ],
    'Pickup': [
      'Ford',
      'Chevrolet',
      'Ram',
      'Toyota',
      'GMC',
      'Nissan',
      'Honda',
      'Jeep',
      'Isuzu',
      'Mitsubishi',
    ],
    'Motorcycle': [
      'Honda',
      'Yamaha',
      'Kawasaki',
      'Suzuki',
      'Harley-Davidson',
      'Ducati',
      'BMW',
      'Triumph',
      'KTM',
      'Aprilia',
    ],
  };

  final Map<String, List<String>> brandModels = {
    // Sedans / Common
    'Toyota': [
      'Camry 2024',
      'Corolla 2024',
      'Yaris 2023',
      'Avalon 2022',
      'Prius 2024',
    ],
    'Honda': [
      'Civic 2024',
      'Accord 2024',
      'CR-V 2024',
      'Pilot 2023',
      'City 2023',
    ],
    'Nissan': [
      'Altima 2024',
      'Sentra 2024',
      'Patrol 2024',
      'Pathfinder 2023',
      'Sunny 2023',
    ],
    'Hyundai': [
      'Elantra 2024',
      'Sonata 2024',
      'Tucson 2024',
      'Santa Fe 2024',
      'Accent 2023',
    ],
    'Kia': [
      'Cerato 2024',
      'Optima 2024',
      'Sportage 2024',
      'Sorento 2023',
      'Rio 2023',
    ],
    'BMW': [
      '3 Series 2024',
      '5 Series 2024',
      'X3 2024',
      'X5 2024',
      '7 Series 2024',
    ],
    'Mercedes-Benz': [
      'C-Class 2024',
      'E-Class 2024',
      'GLC 2024',
      'GLE 2024',
      'S-Class 2024',
    ],
    'Audi': ['A3 2024', 'A4 2024', 'Q5 2024', 'Q7 2024', 'A6 2024'],
    'Chevrolet': [
      'Malibu 2024',
      'Tahoe 2024',
      'Silverado 2024',
      'Equinox 2023',
      'Suburban 2023',
    ],
    'Ford': [
      'Mustang 2024',
      'Explorer 2024',
      'F-150 2024',
      'Ranger 2023',
      'Edge 2023',
    ],

    // Pickups / SUVs exclusive
    'Jeep': [
      'Grand Cherokee 2024',
      'Wrangler 2024',
      'Compass 2024',
      'Renegade 2023',
      'Gladiator 2024',
    ],
    'Ram': [
      '1500 2024',
      '2500 2024',
      '3500 2024',
      'Dakota 2011',
      'ProMaster 2024',
    ],
    'GMC': [
      'Sierra 1500 2024',
      'Canyon 2024',
      'Yukon 2024',
      'Terrain 2024',
      'Acadia 2024',
    ],
    'Isuzu': [
      'D-Max 2024',
      'MU-X 2024',
      'N-Series 2023',
      'F-Series 2023',
      'Panther 2020',
    ],
    'Mitsubishi': [
      'Triton/L200 2024',
      'Pajero 2021',
      'Outlander 2024',
      'Montero 2024',
      'Mirage 2024',
    ],

    // Motorcycles
    'Yamaha': [
      'YZF-R1 2024',
      'MT-09 2024',
      'YZF-R6 2020',
      'Tenere 700 2024',
      'XMAX 2024',
    ],
    'Kawasaki': [
      'Ninja ZX-10R 2024',
      'Z900 2024',
      'Ninja 400 2023',
      'Versys 650 2024',
      'Vulcan S 2024',
    ],
    'Suzuki': [
      'Hayabusa 2024',
      'GSX-R1000 2024',
      'V-Strom 650 2024',
      'SV650 2024',
      'Boulevard 2024',
    ],
    'Harley-Davidson': [
      'Street Glide 2024',
      'Road Glide 2024',
      'Fat Boy 2024',
      'Iron 883 2022',
      'Pan America 2024',
    ],
    'Ducati': [
      'Panigale V4 2024',
      'Multistrada V4 2024',
      'Monster 2024',
      'Diavel V4 2024',
      'Streetfighter 2024',
    ],
    'Triumph': [
      'Bonneville T120 2024',
      'Tiger 900 2024',
      'Speed Triple 2024',
      'Street Twin 2024',
      'Rocket 3 2024',
    ],
    'KTM': [
      '1290 Super Duke 2024',
      '890 Adventure 2024',
      '390 Duke 2024',
      'RC 390 2024',
      '690 SMC R 2024',
    ],
    'Aprilia': [
      'RSV4 2024',
      'Tuono V4 2024',
      'RS 660 2024',
      'Tuareg 660 2024',
      'Shiver 900 2020',
    ],
  };

  @override
  void initState() {
    super.initState();
    _loadSelectedVehicle();
  }

  Future<void> _loadSelectedVehicle() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      savedVehicleString = prefs.getString('selected_vehicle');
      selectedBrand = prefs.getString('carName');
      selectedModel = prefs.getString('carModel');
      selectedCategory =
          prefs.getString('selected_vehicle_type') ?? selectedCategory;
    });
  }

  Future<void> _saveVehicle() async {
    if (selectedBrand == null || selectedModel == null) return;

    final vehicleString = '$selectedBrand $selectedModel';
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('selected_vehicle', vehicleString);
    await prefs.setString('selected_vehicle_type', selectedCategory);
    await prefs.setString('carName', selectedBrand!);
    await prefs.setString('carModel', selectedModel!);

    setState(() {
      savedVehicleString = vehicleString;
    });

    if (mounted) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            backgroundColor: AppThemeDark.primaryColor,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: Text(
              'Success!',
              style: TextStyle(
                color: AppThemeDark.textColor,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              'Your vehicle ($vehicleString) has been selected successfully. You can now go to the Home screen to choose a service.',
              style: TextStyle(
                color: AppThemeDark.textColor.withOpacity(0.8),
                fontSize: 16,
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(
                  'Cancel',
                  style: TextStyle(
                    color: AppThemeDark.textColor.withOpacity(0.6),
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppThemeDark.focusAndButtonColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(context); // Close dialog
                  // Navigate to CustomerDashboard (Home tab is default)
                  Navigator.pushNamedAndRemoveUntil(
                    context,
                    '/customer',
                    (route) => false,
                  );
                },
                child: const Text(
                  'Go to Home',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppThemeDark.primaryColor,
      appBar: AppBar(
        backgroundColor: AppThemeDark.primaryColor,
        elevation: 0,
        title: Text(
          'Select Vehicle',
          style: TextStyle(
            color: AppThemeDark.textColor,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (savedVehicleString != null) ...[
                _buildCurrentVehicleCard(),
                const SizedBox(height: 24),
              ],
              Text(
                'Vehicle Category',
                style: TextStyle(
                  color: AppThemeDark.textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildCategories(),
              const SizedBox(height: 24),

              Text(
                'Select Brand',
                style: TextStyle(
                  color: AppThemeDark.textColor,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              _buildBrandsGrid(),
              const SizedBox(height: 24),

              _buildModelDropdown(),
              const SizedBox(height: 32),

              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        (selectedBrand != null && selectedModel != null)
                        ? AppThemeDark.focusAndButtonColor
                        : AppThemeDark.itemColor,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  onPressed: (selectedBrand != null && selectedModel != null)
                      ? _saveVehicle
                      : null,
                  child: Text(
                    'Select Vehicle',
                    style: TextStyle(
                      color: (selectedBrand != null && selectedModel != null)
                          ? Colors.white
                          : AppThemeDark.textColor.withOpacity(0.5),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCurrentVehicleCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppThemeDark.itemColor,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppThemeDark.textColor.withOpacity(0.05),
          width: 1,
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppThemeDark.primaryColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.directions_car_outlined,
              color: AppThemeDark.focusAndButtonColor,
              size: 24,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Current Vehicle',
                  style: TextStyle(
                    color: AppThemeDark.textColor.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  savedVehicleString ?? '',
                  style: TextStyle(
                    color: AppThemeDark.textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Icon(Icons.check_circle, color: AppThemeDark.greenColor),
        ],
      ),
    );
  }

  Widget _buildCategories() {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(categories.length, (index) {
          final isSelected = selectedCategory == categories[index];
          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = categories[index];
                selectedBrand = null;
                selectedModel = null;
              });
            },
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: isSelected
                    ? AppThemeDark.focusAndButtonColor
                    : AppThemeDark.itemColor,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isSelected
                      ? AppThemeDark.focusAndButtonColor
                      : AppThemeDark.textColor.withOpacity(0.1),
                ),
              ),
              child: Text(
                categories[index],
                style: TextStyle(
                  color: isSelected ? Colors.white : AppThemeDark.textColor,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildBrandsGrid() {
    final brands = categoryBrands[selectedCategory] ?? [];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 2.5,
      ),
      itemCount: brands.length,
      itemBuilder: (context, index) {
        final brand = brands[index];
        final isSelected = selectedBrand == brand;
        return GestureDetector(
          onTap: () {
            setState(() {
              selectedBrand = brand;
              selectedModel = null;
            });
          },
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: isSelected
                  ? AppThemeDark.focusAndButtonColor.withOpacity(0.1)
                  : AppThemeDark.itemColor,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isSelected
                    ? AppThemeDark.focusAndButtonColor
                    : AppThemeDark.textColor.withOpacity(0.1),
              ),
            ),
            child: Text(
              brand,
              style: TextStyle(
                color: isSelected
                    ? AppThemeDark.focusAndButtonColor
                    : AppThemeDark.textColor,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildModelDropdown() {
    if (selectedBrand == null) return const SizedBox();

    final models =
        brandModels[selectedBrand!] ??
        [
          'Model A 2024',
          'Model B 2024',
          'Model C 2023',
          'Model D 2022',
          'Model E 2021',
        ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Select Model',
          style: TextStyle(
            color: AppThemeDark.textColor,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: BoxDecoration(
            color: AppThemeDark.itemColor,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppThemeDark.textColor.withOpacity(0.1)),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<String>(
              value: selectedModel,
              hint: Text(
                'Choose a model',
                style: TextStyle(
                  color: AppThemeDark.textColor.withOpacity(0.5),
                ),
              ),
              dropdownColor: AppThemeDark.itemColor,
              icon: Icon(
                Icons.keyboard_arrow_down,
                color: AppThemeDark.textColor,
              ),
              isExpanded: true,
              items: models.map((model) {
                return DropdownMenuItem<String>(
                  value: model,
                  child: Text(
                    model,
                    style: TextStyle(color: AppThemeDark.textColor),
                  ),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  selectedModel = value;
                });
              },
            ),
          ),
        ),
      ],
    );
  }
}
