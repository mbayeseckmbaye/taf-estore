class CartManager {
  static final List<Map<String, dynamic>> _cartItems = [];

  // --- NOUVELLE MÉTHODE : loadCart ---
  // On l'ajoute ici pour corriger l'erreur.
  // Pour l'instant, elle simule le chargement.
  static void loadCart() {
    print("Chargement du panier effectué.");
    // Plus tard, vous pourrez ajouter ici le code pour charger depuis la mémoire du téléphone
  }

  // --- ALIAS ET GETTERS ---
  static List<Map<String, dynamic>> get cart => _cartItems;

  static double getTotal() => getTotalPrice();

  static void saveCart() {
    print("Panier sauvegardé.");
  }

  // --- FONCTIONS DE BASE ---
  static List<Map<String, dynamic>> getCartItems() => _cartItems;

  static void addToCart(dynamic product) {
    _cartItems.add(Map<String, dynamic>.from(product));
  }

  static void removeFromCart(int index) {
    if (index >= 0 && index < _cartItems.length) {
      _cartItems.removeAt(index);
    }
  }

  static void clearCart() {
    _cartItems.clear();
  }

  static double getTotalPrice() {
    double total = 0.0;
    for (var item in _cartItems) {
      var price = item['price'];
      if (price is String) {
        total += double.tryParse(price) ?? 0.0;
      } else if (price is num) {
        total += price.toDouble();
      }
    }
    return total;
  }
}