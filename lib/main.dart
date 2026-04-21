import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ProductPage(),
    );
  }
}

// ================= PRODUCT LIST PAGE =================
class ProductPage extends StatelessWidget {
  Future<List<Product>> fetchProducts() async {
    final url = Uri.https('fakestoreapi.com', '/products');

    final response = await http.get(url);

    if (response.statusCode == 200) {
      List data = json.decode(response.body);
      return data.map((e) => Product.fromMap(e)).toList();
    } else {
      throw Exception("Failed to load products");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Products")),
      body: FutureBuilder<List<Product>>(
        future: fetchProducts(),
        builder: (context, snapshot) {

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error loading data"));
          }

          final products = snapshot.data!;

          return ListView.builder(
            itemCount: products.length,
            itemBuilder: (context, index) {

              final product = products[index];

              return InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  );
                },
                child: Card(
                  margin: EdgeInsets.all(10),
                  child: Row(
                    children: [

                      // IMAGE
                      Container(
                        width: 120,
                        height: 120,
                        padding: EdgeInsets.all(10),
                        child: Image.network(product.image, fit: BoxFit.contain),
                      ),

                      // DETAILS
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.all(10),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [

                              Text(product.title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontWeight: FontWeight.bold)),

                              SizedBox(height: 5),

                              Text(product.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis),

                              SizedBox(height: 5),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(product.category),
                                  Text("₹ ${product.price}"),
                                ],
                              )
                            ],
                          ),
                        ),
                      )
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

// ================= DETAIL PAGE =================
class ProductDetailPage extends StatelessWidget {
  final Product product;

  ProductDetailPage({required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Product Details")),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Center(
              child: Image.network(product.image, height: 200),
            ),

            SizedBox(height: 20),

            Text(product.title,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),

            SizedBox(height: 10),

            Text(product.description),

            SizedBox(height: 10),

            Text("Category: ${product.category}"),

            SizedBox(height: 10),

            Text("Price: ₹ ${product.price}",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),

            SizedBox(height: 10),

            Text("Rating: ⭐ ${product.rating.rate}")
          ],
        ),
      ),
    );
  }
}

// ================= MODEL =================
class Product {
  final int id;
  final String title;
  final String description;
  final String category;
  final String image;
  final double price;
  final Rating rating;

  Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.image,
    required this.price,
    required this.rating,
  });

  factory Product.fromMap(Map<String, dynamic> map) {
    return Product(
      id: map['id'],
      title: map['title'],
      description: map['description'],
      category: map['category'],
      image: map['image'],
      price: (map['price'] as num).toDouble(),
      rating: Rating.fromMap(map['rating']),
    );
  }
}

class Rating {
  final double rate;
  final int count;

  Rating({required this.rate, required this.count});

  factory Rating.fromMap(Map<String, dynamic> map) {
    return Rating(
      rate: (map['rate'] as num).toDouble(),
      count: map['count'],
    );
  }
}