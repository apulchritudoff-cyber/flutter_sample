import 'package:flutter/material.dart';
import '../models/restaurant_model.dart';
import '../services/firestore_service.dart';

class CommunityScreen extends StatelessWidget {
  const CommunityScreen({super.key});

  void _showAddRestaurantDialog(BuildContext context) {
    final nameController = TextEditingController();
    final cuisineController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Restaurant"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: "Restaurant Name"),
            ),
            TextField(
              controller: cuisineController,
              decoration: const InputDecoration(labelText: "Cuisine"),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () async {
              if (nameController.text.isNotEmpty && cuisineController.text.isNotEmpty) {
                final newRestaurant = RestaurantModel(
                  id: '',
                  name: nameController.text,
                  cuisine: cuisineController.text,
                  rating: 0.0,
                  reviewCount: 0,
                );
                await FirestoreService.addRestaurant(newRestaurant);
                if (context.mounted) Navigator.pop(context);
              }
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  void _showRatingDialog(BuildContext context, RestaurantModel restaurant) {
    double selectedRating = 5.0;
    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          title: Text("Rate ${restaurant.name}"),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text("How many stars?"),
              Slider(
                value: selectedRating,
                min: 1,
                max: 5,
                divisions: 4,
                label: selectedRating.toString(),
                onChanged: (value) => setState(() => selectedRating = value),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                try {
                  await FirestoreService.addReview(restaurant.id, selectedRating);
                  if (context.mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Review submitted!')),
                    );
                  }
                } catch (e) {
                  if (context.mounted) {
                    Navigator.pop(context);
                    String message = "Error submitting review";
                    if (e.toString().contains("ALREADY_REVIEWED")) {
                      message = "You have already reviewed this restaurant!";
                    }
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(message)),
                    );
                  }
                }
              },
              child: const Text("Submit"),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Community Restaurants'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddRestaurantDialog(context),
          ),
        ],
      ),
      body: StreamBuilder<List<RestaurantModel>>(
        stream: FirestoreService.getRestaurants(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text("No restaurants added yet. Be the first!"));
          }

          final restaurants = snapshot.data!;
          return ListView.builder(
            itemCount: restaurants.length,
            itemBuilder: (context, index) {
              final restaurant = restaurants[index];
              return FutureBuilder<bool>(
                future: FirestoreService.hasUserReviewed(restaurant.id),
                builder: (context, reviewSnapshot) {
                  final hasReviewed = reviewSnapshot.data ?? false;
                  
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ListTile(
                      title: Text(restaurant.name, style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text("${restaurant.cuisine} • ⭐ ${restaurant.rating.toStringAsFixed(1)} (${restaurant.reviewCount} reviews)"),
                      trailing: IconButton(
                        icon: Icon(
                          hasReviewed ? Icons.star : Icons.star_border,
                          color: Colors.amber,
                        ),
                        onPressed: hasReviewed 
                          ? () => ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('You have already reviewed this restaurant')),
                            )
                          : () => _showRatingDialog(context, restaurant),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddRestaurantDialog(context),
        child: const Icon(Icons.restaurant),
      ),
    );
  }
}
