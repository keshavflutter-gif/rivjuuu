import '../../models/restaurant/menu_asset_api_model.dart';
import '../../services/restaurant/menu_asset_service.dart';

abstract class MenuAssetRepository {
  Future<UploadMenuAssetResponse> uploadMenuAsset({
    required String authToken,
    required String filePath,
  });

  Future<UploadMenuAssetResponse> updateMenuAsset({
    required String authToken,
    required String assetId,
    required String filePath,
  });

  Future<DeleteMenuAssetResponse> deleteMenuAsset({
    required String authToken,
    required String assetId,
  });

  Future<MenuAssetListResponse> getMenuAssets({
    required String authToken,
  });
}

class DefaultMenuAssetRepository implements MenuAssetRepository {
  final MenuAssetService _service;

  DefaultMenuAssetRepository({MenuAssetService? service})
      : _service = service ?? MenuAssetService();

  @override
  Future<UploadMenuAssetResponse> uploadMenuAsset({
    required String authToken,
    required String filePath,
  }) {
    return _service.uploadMenuAsset(authToken: authToken, filePath: filePath);
  }

  @override
  Future<UploadMenuAssetResponse> updateMenuAsset({
    required String authToken,
    required String assetId,
    required String filePath,
  }) {
    return _service.updateMenuAsset(
      authToken: authToken,
      assetId: assetId,
      filePath: filePath,
    );
  }

  @override
  Future<DeleteMenuAssetResponse> deleteMenuAsset({
    required String authToken,
    required String assetId,
  }) {
    return _service.deleteMenuAsset(authToken: authToken, assetId: assetId);
  }

  @override
  Future<MenuAssetListResponse> getMenuAssets({
    required String authToken,
  }) {
    return _service.getMenuAssets(authToken: authToken);
  }
}

