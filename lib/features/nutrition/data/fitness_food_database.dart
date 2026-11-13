import 'package:fitnessapp/features/nutrition/models/food_model.dart';

class FitnessFoodDatabase {
  static const List<FoodModel> stapleFoods = [
    // --- EGGS ---
    FoodModel(
      id: 'egg_whole',
      name: 'Whole Egg (Large, Boiled or Raw)',
      calories: 72,
      protein: 6.3,
      carbs: 0.4,
      fat: 4.8,
      servingSize: 1,
      servingUnit: 'large egg (50g)',
      image: 'https://images.unsplash.com/photo-1582722872445-44dc5f7e3c8f?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'egg_whites',
      name: 'Egg Whites (Liquid or Cooked)',
      calories: 52,
      protein: 10.9,
      carbs: 0.7,
      fat: 0.2,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1506976785307-8732e854ad03?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'egg_scrambled',
      name: 'Scrambled Eggs (2 Large Eggs)',
      calories: 182,
      protein: 12.2,
      carbs: 2.0,
      fat: 13.0,
      servingSize: 2,
      servingUnit: 'eggs (120g)',
      image: 'https://images.unsplash.com/photo-1525351484163-7529414344d8?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'egg_fried',
      name: 'Fried Egg (Sunny Side Up)',
      calories: 90,
      protein: 6.3,
      carbs: 0.4,
      fat: 7.0,
      servingSize: 1,
      servingUnit: 'egg',
      image: 'https://images.unsplash.com/photo-1565299585323-38d6b0865b47?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'egg_omelette',
      name: 'Omelette (Plain 2 Eggs)',
      calories: 188,
      protein: 12.8,
      carbs: 1.2,
      fat: 14.5,
      servingSize: 1,
      servingUnit: 'omelette',
      image: 'https://images.unsplash.com/photo-1510693206972-df098062cb71?auto=format&fit=crop&w=400&q=80',
    ),

    // --- OATS & CEREALS ---
    FoodModel(
      id: 'oats_rolled',
      name: 'Rolled Oats (Raw, 100g)',
      calories: 389,
      protein: 16.9,
      carbs: 66.0,
      fat: 6.9,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1517673132405-a56a62b18caf?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'oats_cooked',
      name: 'Cooked Oatmeal (with water)',
      calories: 158,
      protein: 6.0,
      carbs: 28.0,
      fat: 2.5,
      servingSize: 1,
      servingUnit: 'cup (234g)',
      image: 'https://images.unsplash.com/photo-1584776296944-ab6fb57b0bdd?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'oats_quaker',
      name: 'Quaker Rolled Oats',
      calories: 150,
      protein: 5.0,
      carbs: 27.0,
      fat: 2.5,
      servingSize: 40,
      servingUnit: 'g (1/2 cup)',
      image: 'https://images.unsplash.com/photo-1589301760014-d929f3979dbc?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'oats_steel_cut',
      name: 'Steel Cut Oats',
      calories: 375,
      protein: 12.5,
      carbs: 68.0,
      fat: 6.2,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1517673132405-a56a62b18caf?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'oat_milk',
      name: 'Oat Milk (Unsweetened)',
      calories: 120,
      protein: 3.0,
      carbs: 16.0,
      fat: 5.0,
      servingSize: 240,
      servingUnit: 'ml (1 cup)',
      image: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&w=400&q=80',
    ),

    // --- BANANAS & FRUITS ---
    FoodModel(
      id: 'banana_medium',
      name: 'Fresh Banana (Medium, 118g)',
      calories: 105,
      protein: 1.3,
      carbs: 27.0,
      fat: 0.3,
      servingSize: 1,
      servingUnit: 'medium banana',
      image: 'https://images.unsplash.com/photo-1571771894821-ce9b6c11b08e?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'banana_large',
      name: 'Fresh Banana (Large, 136g)',
      calories: 121,
      protein: 1.5,
      carbs: 31.0,
      fat: 0.4,
      servingSize: 1,
      servingUnit: 'large banana',
      image: 'https://images.unsplash.com/photo-1528825871115-3581a5387919?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'apple_medium',
      name: 'Fresh Apple (Medium)',
      calories: 95,
      protein: 0.5,
      carbs: 25.0,
      fat: 0.3,
      servingSize: 1,
      servingUnit: 'medium apple (182g)',
      image: 'https://images.unsplash.com/photo-1560806887-1e4cd0b6cbd6?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'blueberries',
      name: 'Fresh Blueberries',
      calories: 84,
      protein: 1.1,
      carbs: 21.0,
      fat: 0.5,
      servingSize: 1,
      servingUnit: 'cup (148g)',
      image: 'https://images.unsplash.com/photo-1498557850523-fd3d118b962e?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'strawberries',
      name: 'Fresh Strawberries',
      calories: 49,
      protein: 1.0,
      carbs: 11.7,
      fat: 0.5,
      servingSize: 1,
      servingUnit: 'cup (152g)',
      image: 'https://images.unsplash.com/photo-1464965911861-746a04b4bca6?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'avocado',
      name: 'Avocado (Whole)',
      calories: 240,
      protein: 3.0,
      carbs: 12.0,
      fat: 22.0,
      servingSize: 1,
      servingUnit: 'avocado (150g)',
      image: 'https://images.unsplash.com/photo-1523049673857-eb18f1d7b578?auto=format&fit=crop&w=400&q=80',
    ),

    // --- CHICKEN & MEAT ---
    FoodModel(
      id: 'chicken_breast_grilled',
      name: 'Grilled Chicken Breast',
      calories: 165,
      protein: 31.0,
      carbs: 0.0,
      fat: 3.6,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1532550907401-a500c9a57435?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'chicken_breast_raw',
      name: 'Raw Chicken Breast (Skinless)',
      calories: 120,
      protein: 26.0,
      carbs: 0.0,
      fat: 1.5,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1604503468506-a8da13d82791?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'chicken_thigh',
      name: 'Chicken Thigh (Cooked, Skinless)',
      calories: 209,
      protein: 26.0,
      carbs: 0.0,
      fat: 10.9,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1587593810167-a84920ea0781?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'ground_beef_lean',
      name: 'Lean Ground Beef (90/10)',
      calories: 217,
      protein: 26.1,
      carbs: 0.0,
      fat: 11.8,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1588168333986-5078d3ae3976?auto=format&fit=crop&w=400&q=80',
    ),

    // --- FISH & SEAFOOD ---
    FoodModel(
      id: 'salmon_grilled',
      name: 'Salmon Fillet (Grilled)',
      calories: 206,
      protein: 22.0,
      carbs: 0.0,
      fat: 12.3,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1519708227418-c8fd9a32b7a2?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'tuna_canned',
      name: 'Tuna (Canned in Water, Drained)',
      calories: 116,
      protein: 25.5,
      carbs: 0.0,
      fat: 0.8,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1501595091296-3aa970afb3ff?auto=format&fit=crop&w=400&q=80',
    ),

    // --- DAIRY & PROTEIN ---
    FoodModel(
      id: 'greek_yogurt',
      name: 'Greek Yogurt (Plain 0% Fat)',
      calories: 59,
      protein: 10.0,
      carbs: 3.6,
      fat: 0.4,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1488477181946-6428a0291777?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'whey_protein',
      name: 'Whey Protein Powder (1 Scoop)',
      calories: 120,
      protein: 24.0,
      carbs: 3.0,
      fat: 1.5,
      servingSize: 1,
      servingUnit: 'scoop (30g)',
      image: 'https://images.unsplash.com/photo-1579722821273-0f6c7d44362f?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'paneer_cottage_cheese',
      name: 'Paneer / Cottage Cheese',
      calories: 265,
      protein: 18.3,
      carbs: 1.2,
      fat: 20.8,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1631452180519-c014fe946bc7?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'milk_whole',
      name: 'Whole Milk (Cow)',
      calories: 149,
      protein: 7.7,
      carbs: 11.7,
      fat: 8.0,
      servingSize: 244,
      servingUnit: 'ml (1 cup)',
      image: 'https://images.unsplash.com/photo-1550583724-b2692b85b150?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'almond_milk',
      name: 'Almond Milk (Unsweetened)',
      calories: 30,
      protein: 1.0,
      carbs: 1.0,
      fat: 2.5,
      servingSize: 240,
      servingUnit: 'ml (1 cup)',
      image: 'https://images.unsplash.com/photo-1568651760467-33c0be8b3206?auto=format&fit=crop&w=400&q=80',
    ),

    // --- CARBS & GRAINS ---
    FoodModel(
      id: 'rice_white_cooked',
      name: 'White Basmati Rice (Cooked)',
      calories: 130,
      protein: 2.7,
      carbs: 28.0,
      fat: 0.3,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1536304993881-ff6e9eefa2a6?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'rice_brown_cooked',
      name: 'Brown Rice (Cooked)',
      calories: 111,
      protein: 2.6,
      carbs: 23.0,
      fat: 0.9,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1586201375761-83865001e31c?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'sweet_potato',
      name: 'Sweet Potato (Baked or Boiled)',
      calories: 90,
      protein: 2.0,
      carbs: 20.7,
      fat: 0.2,
      servingSize: 100,
      servingUnit: 'g',
      image: 'https://images.unsplash.com/photo-1596097635121-14b63b7a0c19?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'bread_whole_wheat',
      name: 'Whole Wheat Bread (1 Slice)',
      calories: 69,
      protein: 3.6,
      carbs: 12.0,
      fat: 0.9,
      servingSize: 1,
      servingUnit: 'slice (28g)',
      image: 'https://images.unsplash.com/photo-1509440159596-0249088772ff?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'roti_chapati',
      name: 'Roti / Chapati (Whole Wheat)',
      calories: 120,
      protein: 3.5,
      carbs: 22.0,
      fat: 2.0,
      servingSize: 1,
      servingUnit: 'roti (40g)',
      image: 'https://images.unsplash.com/photo-1565557623262-b51c2513a641?auto=format&fit=crop&w=400&q=80',
    ),

    // --- NUTS & SPREADS ---
    FoodModel(
      id: 'peanut_butter',
      name: 'Peanut Butter (Smooth or Crunchy)',
      calories: 188,
      protein: 8.0,
      carbs: 6.0,
      fat: 16.0,
      servingSize: 2,
      servingUnit: 'tbsp (32g)',
      image: 'https://images.unsplash.com/photo-1588710929895-36427d1a5806?auto=format&fit=crop&w=400&q=80',
    ),
    FoodModel(
      id: 'almonds_raw',
      name: 'Raw Almonds (Handful)',
      calories: 164,
      protein: 6.0,
      carbs: 6.1,
      fat: 14.2,
      servingSize: 1,
      servingUnit: 'oz / 23 almonds (28g)',
      image: 'https://images.unsplash.com/photo-1508061253366-f7da158b6d46?auto=format&fit=crop&w=400&q=80',
    ),
  ];

  /// Searches the fitness database with word matching and rank scoring
  static List<FoodModel> search(String query) {
    final clean = query.trim().toLowerCase();
    if (clean.isEmpty) return stapleFoods;

    final queryWords = clean.split(' ').where((w) => w.isNotEmpty).toList();

    final List<MapEntry<FoodModel, int>> scored = [];

    for (final food in stapleFoods) {
      final name = food.name.toLowerCase();
      int score = 0;

      // Exact match bonus
      if (name == clean) {
        score += 100;
      }

      // Starts with query
      if (name.startsWith(clean)) {
        score += 50;
      }

      // Word boundary match
      for (final word in queryWords) {
        if (name.contains(word)) {
          score += 20;
          // Bonus if a word in name starts with query word
          final words = name.split(' ');
          if (words.any((w) => w.startsWith(word))) {
            score += 15;
          }
        }
      }

      if (score > 0) {
        scored.add(MapEntry(food, score));
      }
    }

    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.map((e) => e.key).toList();
  }
}
