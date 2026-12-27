class Product {
  final String id;
  final String name;
  final double price;
  int _stock;

  Product(this.id, this.name, this.price, this._stock);

  int get stock => _stock;

  bool reduceStock(int quantity) {
    if (quantity <= 0 || quantity > _stock) {
      return false;
    }
    _stock -= quantity;
    return true;
  }

  void increaseStock(int quantity) {
    if (quantity > 0) {
      _stock += quantity;
    }
  }

  void displayInfo() {
    print('[$id] $name | Price: $price EGP | Stock: $_stock');
  }
}

class CartItem {
  final Product product;
  int quantity;

  CartItem(this.product, this.quantity);

  double get totalPrice => product.price * quantity;
}

class ShoppingCart {
  final Map<String, CartItem> _items = {};

  List<CartItem> get items => _items.values.toList();
  bool get isEmpty => _items.isEmpty;

  void addProduct(Product product, int quantity) {
    if (quantity <= 0) {
      print('Error: Quantity must be greater than zero.');
      return;
    }
    final currentQty = _items[product.id]?.quantity ?? 0;
    if (currentQty + quantity > product.stock) {
      print(
        'Error: Not enough stock for ${product.name}. Available: ${product.stock}',
      );
      return;
    }
    if (_items.containsKey(product.id)) {
      _items[product.id]!.quantity += quantity;
    } else {
      _items[product.id] = CartItem(product, quantity);
    }
    print('Added $quantity x ${product.name} to cart.');
  }

  void updateQuantity(String productId, int newQuantity) {
    final item = _items[productId];
    if (item == null) {
      print('Error: Product not found in cart.');
      return;
    }
    if (newQuantity <= 0) {
      removeProduct(productId);
      return;
    }
    if (newQuantity > item.product.stock) {
      print(
        'Error: Only ${item.product.stock} left in stock for ${item.product.name}.',
      );
      return;
    }
    item.quantity = newQuantity;
    print('Updated ${item.product.name} quantity to $newQuantity.');
  }

  void removeProduct(String productId) {
    final removed = _items.remove(productId);
    if (removed == null) {
      print('Error: Product not found in cart.');
      return;
    }
    print('Removed ${removed.product.name} from cart.');
  }

  double calculateSubtotal() {
    double total = 0.0;
    for (final item in _items.values) {
      total += item.totalPrice;
    }
    return total;
  }

  void clear() {
    _items.clear();
  }

  void displayCart() {
    print('--- Shopping Cart ---');
    if (_items.isEmpty) {
      print('Cart is empty.');
      return;
    }
    for (final item in _items.values) {
      print('${item.product.name} x ${item.quantity} = ${item.totalPrice} EGP');
    }
    print('Subtotal: ${calculateSubtotal()} EGP');
  }
}

abstract class Discount {
  double apply(double amount);
}

class PercentageDiscount extends Discount {
  final double percentage;

  PercentageDiscount(this.percentage);

  @override
  double apply(double amount) {
    if (percentage <= 0 || percentage > 100) {
      return amount;
    }
    return amount - (amount * (percentage / 100));
  }
}

class FixedAmountDiscount extends Discount {
  final double discountAmount;

  FixedAmountDiscount(this.discountAmount);

  @override
  double apply(double amount) {
    final result = amount - discountAmount;
    return result < 0 ? 0.0 : result;
  }
}

abstract class PaymentMethod {
  bool pay(double amount);
}

class CreditCardPayment extends PaymentMethod {
  final String cardNumber;
  double availableBalance;

  CreditCardPayment(this.cardNumber, this.availableBalance);

  @override
  bool pay(double amount) {
    if (cardNumber.length < 12) {
      print('Payment Failed: Invalid card number.');
      return false;
    }
    if (amount > availableBalance) {
      print('Payment Failed: Insufficient card balance.');
      return false;
    }
    availableBalance -= amount;
    print('Paid $amount EGP via Credit Card.');
    return true;
  }
}

class CashOnDeliveryPayment extends PaymentMethod {
  @override
  bool pay(double amount) {
    print('Order confirmed for Cash on Delivery: $amount EGP.');
    return true;
  }
}

class Store {
  final String name;
  final Map<String, Product> _products = {};

  Store(this.name);

  void addProduct(Product product) {
    _products[product.id] = product;
  }

  void checkout(
    ShoppingCart cart,
    PaymentMethod paymentMethod, {
    Discount? discount,
  }) {
    if (cart.isEmpty) {
      print('Error: Cannot checkout with an empty cart.');
      return;
    }

    for (final item in cart.items) {
      if (item.quantity > item.product.stock) {
        print('Error: Insufficient stock for ${item.product.name}.');
        return;
      }
    }

    final subtotal = cart.calculateSubtotal();
    final finalTotal = discount != null ? discount.apply(subtotal) : subtotal;

    print('--- Checkout Summary ---');
    print('Subtotal: $subtotal EGP');
    if (discount != null) {
      print('Final Total after discount: $finalTotal EGP');
    }

    final isPaid = paymentMethod.pay(finalTotal);
    if (!isPaid) {
      print('Order cancelled due to payment failure. Stock unchanged.');
      return;
    }

    for (final item in cart.items) {
      item.product.reduceStock(item.quantity);
    }
    cart.clear();
    print('Order completed successfully.');
  }

  void displayInventory() {
    print('--- $name Inventory ---');
    for (final product in _products.values) {
      product.displayInfo();
    }
  }
}

void main() {
  Store store = Store('Tech Zone');

  Product laptop = Product('P-01', 'Laptop', 25000.0, 5);
  Product mouse = Product('P-02', 'Wireless Mouse', 500.0, 10);
  Product keyboard = Product('P-03', 'Mechanical Keyboard', 1500.0, 4);

  store.addProduct(laptop);
  store.addProduct(mouse);
  store.addProduct(keyboard);

  ShoppingCart cart = ShoppingCart();
  cart.addProduct(laptop, 1);
  cart.addProduct(mouse, 2);
  cart.addProduct(keyboard, 10);
  cart.updateQuantity('P-02', 3);
  cart.displayCart();

  PaymentMethod failingCard = CreditCardPayment('123456789012', 5000.0);
  store.checkout(cart, failingCard, discount: PercentageDiscount(10));

  PaymentMethod validCard = CreditCardPayment('123456789012', 30000.0);
  store.checkout(cart, validCard, discount: FixedAmountDiscount(1500));

  store.displayInventory();
}
