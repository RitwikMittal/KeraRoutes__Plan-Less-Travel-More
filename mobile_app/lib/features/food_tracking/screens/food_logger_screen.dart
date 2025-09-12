// mobile_app/lib/features/food_tracking/screens/food_logger_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

import '../providers/food_provider.dart';
import '../../../shared/widgets/kerala_themed_card.dart';
import '../../../shared/widgets/common_button.dart';
import '../../../shared/widgets/loading_indicator.dart';
import '../../../core/constants/kerala_data.dart';
import '../../../core/models/food_model.dart';

class FoodLoggerScreen extends StatefulWidget {
  const FoodLoggerScreen({Key? key}) : super(key: key);

  @override
  State<FoodLoggerScreen> createState() => _FoodLoggerScreenState();
}

class _FoodLoggerScreenState extends State<FoodLoggerScreen> {
  final _formKey = GlobalKey<FormState>();
  final _restaurantController = TextEditingController();
  final _costController = TextEditingController();
  final _dishController = TextEditingController();
  
  String _selectedMealType = 'lunch';
  String _selectedCuisineType = 'kerala_traditional';
  String _selectedEstablishment = 'restaurant';
  int _serviceRating = 3;
  int _foodRating = 3;
  int _culturalRating = 3;
  int _diningCompanions = 1;
  bool _localRecommendation = false;
  bool _languageBarrier = false;
  
  File? _billPhoto;
  File? _foodPhoto;
  
  @override
  void initState() {
    super.initState();
    _loadFoodEntries();
  }

  @override
  void dispose() {
    _restaurantController.dispose();
    _costController.dispose();
    _dishController.dispose();
    super.dispose();
  }

  Future<void> _loadFoodEntries() async {
    final foodProvider = Provider.of<FoodProvider>(context, listen: false);
    await foodProvider.loadUserFoodEntries();
  }

  Future<void> _takeBillPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    
    if (image != null) {
      setState(() {
        _billPhoto = File(image.path);
      });
      
      // Upload and process bill
      final foodProvider = Provider.of<FoodProvider>(context, listen: false);
      final result = await foodProvider.uploadFoodBill(File(image.path));
      
      if (result != null && result['extracted_data'] != null) {
        // Pre-fill form with OCR data
        final extractedData = result['extracted_data'];
        if (extractedData['total_amount'] != null) {
          _costController.text = extractedData['total_amount'].toString();
        }
        if (extractedData['merchant_name'] != null) {
          _restaurantController.text = extractedData['merchant_name'];
        }
        
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Bill processed! Check the extracted details.'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _takeFoodPhoto() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(source: ImageSource.camera);
    
    if (image != null) {
      setState(() {
        _foodPhoto = File(image.path);
      });
      
      // Upload and process food photo
      final foodProvider = Provider.of<FoodProvider>(context, listen: false);
      final result = await foodProvider.uploadFoodPhoto(File(image.path));
      
      if (result != null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Food photo uploaded!'),
            backgroundColor: Colors.green,
          ),
        );
      }
    }
  }

  Future<void> _saveFoodEntry() async {
    if (_formKey.currentState!.validate()) {
      final dishes = [
        DishItem(
          name: _dishController.text,
          cuisineType: _selectedCuisineType,
          price: double.parse(_costController.text),
          vegetarian: true, // You can add this as a form field
          localSpecialty: _selectedCuisineType == 'kerala_traditional',
        )
      ];

      final foodEntry = FoodConsumption(
        location: FoodLocation(
          restaurantName: _restaurantController.text,
          lat: 8.5241, // You can get this from GPS
          lng: 76.9366,
          cuisineType: _selectedCuisineType,
          establishmentType: _selectedEstablishment,
        ),
        mealType: _selectedMealType,
        dishesOrdered: dishes,
        totalCost: double.parse(_costController.text),
        costPerPerson: double.parse(_costController.text) / _diningCompanions,
        paymentMethod: 'cash', // You can add this as a form field
        serviceRating: _serviceRating,
        foodQualityRating: _foodRating,
        culturalAuthenticityRating: _culturalRating,
        diningCompanions: _diningCompanions,
        localRecommendation: _localRecommendation,
        languageBarrier: _languageBarrier,
      );

      final foodProvider = Provider.of<FoodProvider>(context, listen: false);
      final success = await foodProvider.createFoodEntry(foodEntry);

      if (success) {
        // Clear form
        _formKey.currentState!.reset();
        _restaurantController.clear();
        _costController.clear();
        _dishController.clear();
        setState(() {
          _billPhoto = null;
          _foodPhoto = null;
          _serviceRating = 3;
          _foodRating = 3;
          _culturalRating = 3;
          _diningCompanions = 1;
          _localRecommendation = false;
          _languageBarrier = false;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Food entry saved successfully!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(foodProvider.error ?? 'Failed to save food entry'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            const Text(
              'Log Your Food Experience',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Help us understand Kerala\'s food culture and tourism',
              style: TextStyle(
                color: Colors.grey,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 24),

            // Photo buttons
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _takeBillPhoto,
                    icon: const Icon(Icons.receipt),
                    label: const Text('Scan Bill'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _takeFoodPhoto,
                    icon: const Icon(Icons.camera_alt),
                    label: const Text('Food Photo'),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.all(12),
                    ),
                  ),
                ),
              ],
            ),

            if (_billPhoto != null || _foodPhoto != null) ...[
              const SizedBox(height: 16),
              Row(
                children: [
                  if (_billPhoto != null) ...[
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: FileImage(_billPhoto!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('Bill', style: TextStyle(fontSize: 12)),
                    const SizedBox(width: 16),
                  ],
                  if (_foodPhoto != null) ...[
                    Container(
                      width: 60,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: FileImage(_foodPhoto!),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Text('Food', style: TextStyle(fontSize: 12)),
                  ],
                ],
              ),
            ],

            const SizedBox(height: 24),

            // Form
            KeralaThemedCard(
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Restaurant Name
                    TextFormField(
                      controller: _restaurantController,
                      decoration: const InputDecoration(
                        labelText: 'Restaurant Name',
                        prefixIcon: Icon(Icons.restaurant),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter restaurant name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Dish Name
                    TextFormField(
                      controller: _dishController,
                      decoration: const InputDecoration(
                        labelText: 'Main Dish',
                        prefixIcon: Icon(Icons.lunch_dining),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter dish name';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Cost
                    TextFormField(
                      controller: _costController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Total Cost (₹)',
                        prefixIcon: Icon(Icons.currency_rupee),
                        border: OutlineInputBorder(),
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter cost';
                        }
                        if (double.tryParse(value) == null) {
                          return 'Please enter valid amount';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Dropdowns Row
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedMealType,
                            decoration: const InputDecoration(
                              labelText: 'Meal Type',
                              border: OutlineInputBorder(),
                            ),
                            items: KeralaData.mealTypes.map((type) {
                              return DropdownMenuItem(
                                value: type,
                                child: Text(type.toUpperCase()),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedMealType = value!;
                              });
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedCuisineType,
                            decoration: const InputDecoration(
                              labelText: 'Cuisine',
                              border: OutlineInputBorder(),
                            ),
                            items: KeralaData.cuisineTypes.map((type) {
                              return DropdownMenuItem(
                                value: type,
                                child: Text(
                                  type.replaceAll('_', ' ').toUpperCase(),
                                ),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _selectedCuisineType = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Dining Companions
                    Row(
                      children: [
                        const Text('Dining Companions: '),
                        const SizedBox(width: 8),
                        Container(
                          width: 80,
                          child: DropdownButtonFormField<int>(
                            value: _diningCompanions,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(horizontal: 8, vertical: 8),
                            ),
                            items: List.generate(10, (index) => index + 1).map((count) {
                              return DropdownMenuItem(
                                value: count,
                                child: Text('$count'),
                              );
                            }).toList(),
                            onChanged: (value) {
                              setState(() {
                                _diningCompanions = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Ratings
                    _buildRatingRow('Service Quality', _serviceRating, (rating) {
                      setState(() => _serviceRating = rating);
                    }),
                    _buildRatingRow('Food Quality', _foodRating, (rating) {
                      setState(() => _foodRating = rating);
                    }),
                    _buildRatingRow('Cultural Authenticity', _culturalRating, (rating) {
                      setState(() => _culturalRating = rating);
                    }),

                    const SizedBox(height: 16),

                    // Checkboxes
                    CheckboxListTile(
                      value: _localRecommendation,
                      onChanged: (value) {
                        setState(() {
                          _localRecommendation = value!;
                        });
                      },
                      title: const Text('Recommended by locals'),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),

                    CheckboxListTile(
                      value: _languageBarrier,
                      onChanged: (value) {
                        setState(() {
                          _languageBarrier = value!;
                        });
                      },
                      title: const Text('Language barrier encountered'),
                      controlAffinity: ListTileControlAffinity.leading,
                      contentPadding: EdgeInsets.zero,
                    ),

                    const SizedBox(height: 24),

                    // Save Button
                    Consumer<FoodProvider>(
                      builder: (context, foodProvider, child) {
                        return CommonButton(
                          text: 'Save Food Experience',
                          onPressed: _saveFoodEntry,
                          isLoading: foodProvider.isLoading,
                          icon: Icons.save,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 24),

            // Recent Food Entries
            const Text(
              'Recent Food Entries',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),

            Consumer<FoodProvider>(
              builder: (context, foodProvider, child) {
                if (foodProvider.isLoading) {
                  return const LoadingIndicator(message: 'Loading food entries...');
                }

                if (foodProvider.foodEntries.isEmpty) {
                  return KeralaThemedCard(
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      child: const Column(
                        children: [
                          Icon(Icons.restaurant_menu, size: 48, color: Colors.grey),
                          SizedBox(height: 8),
                          Text(
                            'No food entries yet',
                            style: TextStyle(color: Colors.grey, fontSize: 16),
                          ),
                          Text(
                            'Start logging your Kerala food experiences!',
                            style: TextStyle(color: Colors.grey, fontSize: 14),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                return Column(
                  children: foodProvider.foodEntries.take(5).map((food) {
                    return KeralaThemedCard(
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: const Color(0xFF2E7D32),
                          child: Icon(
                            _getCuisineIcon(food.location.cuisineType),
                            color: Colors.white,
                          ),
                        ),
                        title: Text(food.location.restaurantName),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${food.dishesOrdered.first.name} • ${food.mealType}',
                              style: const TextStyle(fontWeight: FontWeight.w500),
                            ),
                            Text('₹${food.totalCost.toStringAsFixed(0)} for ${food.diningCompanions} ${food.diningCompanions == 1 ? 'person' : 'people'}'),
                          ],
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.star, color: Colors.amber, size: 16),
                            Text('${food.foodQualityRating}/5'),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRatingRow(String label, int rating, Function(int) onChanged) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Row(
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () => onChanged(index + 1),
                child: Icon(
                  Icons.star,
                  color: index < rating ? Colors.amber : Colors.grey.shade300,
                  size: 20,
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  IconData _getCuisineIcon(String cuisineType) {
    switch (cuisineType) {
      case 'kerala_traditional':
        return Icons.local_dining;
      case 'south_indian':
        return Icons.rice_bowl;
      case 'north_indian':
        return Icons.lunch_dining;
      case 'street_food':
        return Icons.fastfood;
      case 'seafood':
        return Icons.set_meal;
      default:
        return Icons.restaurant;
    }
  }
}