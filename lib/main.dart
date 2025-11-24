import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:infinite_scroll_pagination/infinite_scroll_pagination.dart';

import 'models/product_models.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Infinite Scroll Pagination',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Infinite Scroll Pagination'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int offSet = 0;

  late final _pagingController = PagingController<int, Product>(
    getNextPageKey: (state) =>
        state.lastPageIsEmpty ? null : state.nextIntPageKey,
    fetchPage: (pageKey) => addData(pageKey),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(
          widget.title,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(18.0),
        child: PagingListener(
          controller: _pagingController,
          builder: (context, state, fetchNextPage) =>
              PagedListView<int, Product>(
                state: state,
                fetchNextPage: fetchNextPage,
                builderDelegate: PagedChildBuilderDelegate(
                  noItemsFoundIndicatorBuilder: (context) =>
                      const Text("No item found"),
                  animateTransitions: true,
                  newPageProgressIndicatorBuilder: (context) => Padding(
                    padding: const EdgeInsets.all(6),
                    child: Center(child: CircularProgressIndicator(color: Colors.green,)),
                  ),
                  itemBuilder: (context, item, index) => Container(
                    margin: const EdgeInsets.only(top: 10),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.lightBlue.withAlpha(50)),
                    ),
                    child: Card(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                      child: Column(
                        children: [
                          ClipRRect(
                            borderRadius: const BorderRadius.all(
                              Radius.circular(5),
                            ),
                            child: Image(
                              image: NetworkImage(item.images!.first),
                              height: 150,
                              width: MediaQuery.of(context).size.width,
                              fit: BoxFit.cover,
                              errorBuilder: (_, d, s) {
                                return Container(
                                  color: Colors.grey.shade300,
                                  height: 150,
                                  width: MediaQuery.of(context).size.width,
                                  child: const Center(
                                    child: Text(
                                      "Image Not Found -_-",
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                          ListTile(
                            contentPadding: const EdgeInsets.only(
                              right: 10,
                              left: 5,
                            ),
                            title: Text(
                              item.title!,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            subtitle: Text(
                              item.description!,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                              ),
                              maxLines: 2, // Limit to two lines
                              overflow: TextOverflow.ellipsis,
                            ),
                            leading: CircleAvatar(
                              radius: 25,
                              backgroundImage: NetworkImage(item.images!.last),
                            ),
                            trailing: Text(
                              "\$${item.price.toString()}",
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
        ),
      ),
    );
  }

  // Simulates fetching data with 2-second delay
  Future<List<Product>> addData(int page) async {
    final Uri uri = Uri.parse(
      "https://api.escuelajs.co/api/v1/products?offset=$offSet&limit=10",
    );
    final response = await http.get(uri);

    if (response.statusCode == 200) {
      var bodyData = response.body;
      final List<dynamic> parsedList = jsonDecode(bodyData);
      List<Product> newProductsListData = parsedList
          .map((item) => Product.fromJson(item))
          .toList();

      offSet += 10;
      return newProductsListData;
    } else {
      return [];
    }
  }
}
