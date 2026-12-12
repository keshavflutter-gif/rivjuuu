import '../../models/restaurant/restaurant_coupon_api_model.dart';
import '../../services/restaurant/restaurant_coupon_service.dart';

abstract class RestaurantCouponRepository {
  Future<CreateCouponResponse> createCoupon({
    required String authToken,
    required CreateCouponRequest request,
  });

  Future<CouponListResponse> getCoupons({
    required String authToken,
  });

  Future<CreateCouponResponse> updateCoupon({
    required String authToken,
    required String couponId,
    required UpdateCouponRequest request,
  });
}

class DefaultRestaurantCouponRepository implements RestaurantCouponRepository {
  final RestaurantCouponService _service;

  DefaultRestaurantCouponRepository({RestaurantCouponService? service})
      : _service = service ?? RestaurantCouponService();

  @override
  Future<CreateCouponResponse> createCoupon({
    required String authToken,
    required CreateCouponRequest request,
  }) {
    return _service.createCoupon(authToken: authToken, request: request);
  }

  @override
  Future<CouponListResponse> getCoupons({
    required String authToken,
  }) {
    return _service.getCoupons(authToken: authToken);
  }

  @override
  Future<CreateCouponResponse> updateCoupon({
    required String authToken,
    required String couponId,
    required UpdateCouponRequest request,
  }) {
    return _service.updateCoupon(
      authToken: authToken,
      couponId: couponId,
      request: request,
    );
  }
}

