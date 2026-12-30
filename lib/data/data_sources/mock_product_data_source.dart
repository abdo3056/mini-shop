import '../models/product.dart';
import 'product_data_source.dart';

class MockProductDataSource implements ProductDataSource {
  MockProductDataSource({this.delay = const Duration(milliseconds: 800)});

  final Duration delay;

  static bool failNextRequest = false;

  static const List<Map<String, dynamic>> _rawProducts = <Map<String, dynamic>>[
    <String, dynamic>{
      'id': 'p1',
      'name': 'Logitech Gaming headsets',
      'price': 1299.0,
      'imageUrl': 'https://assets.umart.com.au/newsite/images/202501/source_img/Headphones-Logitech-G735-Wireless-Gaming-Headset-White-981-001084-16.jpg',
      'category': 'Electronics',
    },
    <String, dynamic>{
      'id': 'p2',
      'name': 'White Sneakers',
      'price': 899.0,
      'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQF3-UZDBk4BEq-3phOMZ6mFQt1iCE8JSQyilYsTdXAtA&s=10',
      'category': 'Shoes',
    },
    <String, dynamic>{
      'id': 'p3',
      'name': 'Grey Backpack',
      'price': 649.0,
      'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRDJNONmpnQxygmO9q1flaTxz1QdSLu03ZOC8i0qOUvQw&s=10',
      'category': 'Bags',
    },
    <String, dynamic>{
      'id': 'p4',
      'name': 'Phillips LED Lamp',
      'price': 449.0,
      'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcSROeiTj0q4anOcASKuNht8UYC3_Z6ZOvDEyCFrQqELow&s=10',
      'category': 'Home',
    },
    <String, dynamic>{
      'id': 'p5',
      'name': 'Tank Water Bottle',
      'price': 189.0,
      'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTl_37Gk_3DV5Mj_6RLQ4TuhdSaNIr5h1w4-o7Sbhz_lg&s=10',
      'category': 'Home',
    },
    <String, dynamic>{
      'id': 'p6',
      'name': 'LensGo Camera Strap',
      'price': 259.0,
      'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQGTxsRNKa_bC_8luoQt0u9mopAO0XSdTKeFA1NZ5gbbA&s=10',
      'category': 'Photography',
    },
    <String, dynamic>{
      'id': 'p7',
      'name': 'Redmi Smart Watch',
      'price': 1899.0,
      'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcQNYk3IqzsWnVN09gsBjYQk3l3IZ83tIjqpe6oMbp8XOw&s=10',
      'category': 'Electronics',
    },
    <String, dynamic>{
      'id': 'p8',
      'name': 'Notebook A5',
      'price': 129.0,
      'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRSRm1hAQG5Mpb4ma9NUuz-3x1aVWSlcjGiLsU_soCzEA&s=10',
      'category': 'Stationery',
    },
    <String, dynamic>{
      'id': 'p9',
      'name': 'Double Bridge Sunglasses',
      'price': 549.0,
      'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcTRS9mXRHxJzLS8C7gweETa2d396hVXd-VogSSGFulriw&s=10',
      'category': 'Accessories',
    },
    <String, dynamic>{
      'id': 'p10',
      'name': 'Ceramic Mug',
      'price': 149.0,
      'imageUrl': 'https://encrypted-tbn0.gstatic.com/images?q=tbn:ANd9GcRK-Zgc8aOGj3SlF9lXoDp8bNZH5rInv2apT6XMDC2AjA&s=10',
      'category': 'Home',
    },
  ];

  @override
  Future<List<Product>> fetchProducts() async {
    await Future<void>.delayed(delay);

    if (failNextRequest) {
      failNextRequest = false;
      throw Exception('Network unavailable');
    }

    return _rawProducts
        .map((Map<String, dynamic> json) => Product.fromJson(json))
        .toList();
  }
}
