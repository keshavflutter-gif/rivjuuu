import '../../models/restaurant/restaurant_coupon_api_model.dart';
import '../../services/restaurant/restaurant_coupon_service.dart';

abstract class RestaurantCouponRepository {
  Future<CreateCouponResponse> createCoupon({
    required String authToken,
    required CreateCouponRequest request,
  });

  Future<CouponListResponse> getCoupons({
    required String authToken,
    String tab = 'active',
    String locale = 'en',
  });

  Future<CreateCouponResponse> updateCoupon({
    required String authToken,
    required String couponId,
    required UpdateCouponRequest request,
  });

  Future<CouponDetailResponse> getCouponDetails({
    required String authToken,
    required String couponId,
    String locale = 'en',
  });

  Future<CreateCouponResponse> toggleCouponStatus({
    required String authToken,
    required String couponId,
    required bool isActive,
  });

  Future<CreateCouponResponse> reuseCoupon({
    required String authToken,
    required String couponId,
    required String validFrom,
    required String validUntil,
    bool publishAsActive = true,
  });

  Future<DeleteCouponResponse> deleteCoupon({
    required String authToken,
    required String couponId,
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
    String tab = 'active',
    String locale = 'en',
  }) {
    return _service.getCoupons(
      authToken: authToken,
      tab: tab,
      locale: locale,
    );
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

  @override
  Future<CouponDetailResponse> getCouponDetails({
    required String authToken,
    required String couponId,
    String locale = 'en',
  }) {
    return _service.getCouponDetails(
      authToken: authToken,
      couponId: couponId,
      locale: locale,
    );
  }

  @override
  Future<CreateCouponResponse> toggleCouponStatus({
    required String authToken,
    required String couponId,
    required bool isActive,
  }) {
    return _service.toggleCouponStatus(
      authToken: authToken,
      couponId: couponId,
      isActive: isActive,
    );
  }

  @override
  Future<CreateCouponResponse> reuseCoupon({
    required String authToken,
    required String couponId,
    required String validFrom,
    required String validUntil,
    bool publishAsActive = true,
  }) {
    return _service.reuseCoupon(
      authToken: authToken,
      couponId: couponId,
      validFrom: validFrom,
      validUntil: validUntil,
      publishAsActive: publishAsActive,
    );
  }

  @override
  Future<DeleteCouponResponse> deleteCoupon({
    required String authToken,
    required String couponId,
  }) {
    return _service.deleteCoupon(
      authToken: authToken,
      couponId: couponId,
    );
  }
}

