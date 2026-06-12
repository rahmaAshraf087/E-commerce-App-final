class EndPoints {
  static String baseUrl = "https://api.escuelajs.co/api/v1/";

  // Auth
  static String login = "auth/login";
  static String getProfile = "auth/profile";
  static String signUp = "users/";
  static String refreshToken = "auth/refresh-token";

  // Products
  static String getProducts = "products/";
  static String getProductById = "products/"; // + id
  static String getProductsByCategory = "categories/"; // + id + /products

  // Categories
  static String getCategories = "categories/";

  // Files
  static String uploadFile = "files/upload";

  // Users
  static String updateUser = "users/"; // + id (PATCH)
}

class ApiKeys {
  // Auth
  static String email = "email";
  static String password = "password";
  static String name = "name";
  static String avatar = "avatar";
  static String accessToken = "access_token";
  static String refreshToken = "refresh_token";

  // Product
  static String id = "id";
  static String title = "title";
  static String price = "price";
  static String description = "description";
  static String images = "images";
  static String category = "category";

  // Category
  static String categoryId = "id";
  static String categoryName = "name";
  static String categoryImage = "image";

  // User
  static String userId = "id";
  static String userRole = "role";
  static String userAvatar = "avatar";

  // File upload
  static String location = "location";
  static String originalName = "originalname";
}