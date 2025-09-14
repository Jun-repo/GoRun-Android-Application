// ignore_for_file: deprecated_member_use, use_build_context_synchronously

import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:url_launcher/url_launcher.dart';

class DonationPage extends StatefulWidget {
  final bool isDarkMode;

  const DonationPage({super.key, required this.isDarkMode});

  @override
  DonationPageState createState() => DonationPageState();
}

class DonationPageState extends State<DonationPage> {
  final InAppPurchase _inAppPurchase = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  List<ProductDetails> _products = [];
  bool _isAvailable = false;
  bool _isLoading = true;
  String? _errorMessage;

  // Define donation product IDs (must match Google Play Console)
  static const Set<String> _productIds = {
    'donation_1',
    'donation_2',
    'donation_5',
    'donation_10',
    'donation_20',
  };

  @override
  void initState() {
    super.initState();
    _initialize();
  }

  Future<void> _initialize() async {
    // Check if store is available
    final bool available = await _inAppPurchase.isAvailable();
    setState(() {
      _isAvailable = available;
    });

    if (!_isAvailable) {
      setState(() {
        _isLoading = false;
        _errorMessage = 'Store is not available. Please try again later.';
      });
      return;
    }

    // Fetch product details
    final ProductDetailsResponse response = await _inAppPurchase
        .queryProductDetails(_productIds);
    if (response.error != null) {
      setState(() {
        _isLoading = false;
        _errorMessage =
            'Error loading donation options: ${response.error!.message}';
      });
      return;
    }

    setState(() {
      _products = response.productDetails;
      _isLoading = false;
    });

    // Listen to purchase updates
    _subscription = _inAppPurchase.purchaseStream.listen(
      _handlePurchaseUpdates,
      onDone: () => _subscription.cancel(),
      onError: (error) {
        if (kDebugMode) {
          debugPrint('Purchase stream error: $error');
        }
      },
    );
  }

  void _handlePurchaseUpdates(List<PurchaseDetails> purchaseDetailsList) {
    for (final PurchaseDetails purchase in purchaseDetailsList) {
      if (purchase.status == PurchaseStatus.pending) {
        _showPendingUI();
      } else if (purchase.status == PurchaseStatus.error) {
        _handleError(purchase.error!);
      } else if (purchase.status == PurchaseStatus.purchased) {
        _handleSuccessfulPurchase(purchase);
        if (purchase.pendingCompletePurchase) {
          _inAppPurchase.completePurchase(purchase);
        }
      }
    }
  }

  void _showPendingUI() {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Purchase is pending...')));
  }

  void _handleError(IAPError error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Purchase failed: ${error.message}')),
    );
  }

  void _handleSuccessfulPurchase(PurchaseDetails purchase) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Thank you for your donation!')),
    );
  }

  Future<void> _buyProduct(ProductDetails product) async {
    try {
      final PurchaseParam purchaseParam = PurchaseParam(
        productDetails: product,
      );
      await _inAppPurchase.buyConsumable(purchaseParam: purchaseParam);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to initiate donation: $e')),
      );
    }
  }

  Future<void> _rateOnPlayStore() async {
    const String packageName =
        'com.example.go_run'; // Replace with your app's package name
    final Uri url = Uri.parse('market://details?id=$packageName');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open Play Store')),
      );
    }
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;
    final textColor = widget.isDarkMode ? Colors.white : Colors.grey[900]!;
    final backgroundColor = widget.isDarkMode ? Colors.black : Colors.white;

    return Theme(
      data: widget.isDarkMode ? ThemeData.dark() : ThemeData.light(),
      child: Scaffold(
        backgroundColor: backgroundColor,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Padding(
                padding: EdgeInsets.all(screenWidth * 0.04),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.arrow_back_ios_rounded,
                        color: textColor,
                        size: 24,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(vertical: screenWidth * 0.02),
                child: Image.asset(
                  'assets/icons/logo.png',
                  width: screenWidth * 0.3,
                  height: screenWidth * 0.3,
                ),
              ),
              Text(
                'Thank you for using GoRun App',
                style: TextStyle(
                  fontSize: screenWidth * 0.06,
                  fontWeight: FontWeight.bold,
                  color: textColor,
                ),
                textAlign: TextAlign.center,
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenWidth * 0.02,
                ),
                child: Text(
                  'You can donate to help me improve the app, or just to show you appreciate my work.',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: widget.isDarkMode
                        ? Colors.grey[400]
                        : Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: screenWidth * 0.04,
                  vertical: screenWidth * 0.02,
                ),
                child: Text(
                  '5-star ratings and reviews are also a way to support me and the development. I appreciate and read all the love shared!',
                  style: TextStyle(
                    fontSize: screenWidth * 0.04,
                    color: widget.isDarkMode
                        ? Colors.grey[400]
                        : Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
              ),
              Expanded(
                child: _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : _errorMessage != null
                    ? Center(
                        child: Text(
                          _errorMessage!,
                          style: TextStyle(
                            fontSize: screenWidth * 0.04,
                            color: textColor,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      )
                    : GridView.builder(
                        padding: EdgeInsets.symmetric(
                          horizontal: screenWidth * 0.04,
                          vertical: screenWidth * 0.02,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 8.0,
                              mainAxisSpacing: 8.0,
                              childAspectRatio: 1.0,
                            ),
                        itemCount: _products.length + 1, // +1 for rate card
                        itemBuilder: (context, index) {
                          if (index == 0) {
                            // Rate 5 stars card
                            return Container(
                              margin: const EdgeInsets.all(4.0),
                              decoration: BoxDecoration(
                                color: widget.isDarkMode
                                    ? Colors.grey[800]!.withOpacity(0.6)
                                    : Colors.white.withOpacity(0.9),
                                borderRadius: BorderRadius.circular(12.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: textColor.withOpacity(0.1),
                                    spreadRadius: 1,
                                    blurRadius: 5,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: InkWell(
                                onTap: _rateOnPlayStore,
                                borderRadius: BorderRadius.circular(12.0),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(
                                      Icons.star_rate,
                                      color: Colors.yellow[700],
                                      size: screenWidth * 0.1,
                                    ),
                                    Text(
                                      'Rate 5 stars on PlayStore',
                                      style: TextStyle(
                                        fontSize: screenWidth * 0.045,
                                        color: textColor,
                                        fontWeight: FontWeight.w500,
                                      ),
                                      textAlign: TextAlign.center,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          }
                          final product = _products[index - 1];
                          return Container(
                            margin: const EdgeInsets.all(4.0),
                            decoration: BoxDecoration(
                              color: widget.isDarkMode
                                  ? Colors.grey[800]!.withOpacity(0.6)
                                  : Colors.white.withOpacity(0.9),
                              borderRadius: BorderRadius.circular(12.0),
                              boxShadow: [
                                BoxShadow(
                                  color: textColor.withOpacity(0.1),
                                  spreadRadius: 1,
                                  blurRadius: 5,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                            ),
                            child: InkWell(
                              onTap: () => _buyProduct(product),
                              borderRadius: BorderRadius.circular(12.0),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    product.title,
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.045,
                                      color: textColor,
                                      fontWeight: FontWeight.w500,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Text(
                                    product.description,
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.035,
                                      color: widget.isDarkMode
                                          ? Colors.grey[400]
                                          : Colors.grey[600],
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  SizedBox(height: screenWidth * 0.02),
                                  Text(
                                    product.price,
                                    style: TextStyle(
                                      fontSize: screenWidth * 0.04,
                                      color: Colors.orange[700],
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
