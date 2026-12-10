import '../../models/common/static_page_api_model.dart';
import '../../services/common/static_page_service.dart';

abstract class StaticPageRepository {
  Future<StaticPageListResponse> getStaticPages({String? authToken});

  Future<StaticPageDetailResponse> getStaticPageDetail({
    required String id,
    String? authToken,
  });
}

class DefaultStaticPageRepository implements StaticPageRepository {
  final StaticPageService _service;

  DefaultStaticPageRepository({StaticPageService? service})
      : _service = service ?? StaticPageService();

  @override
  Future<StaticPageListResponse> getStaticPages({String? authToken}) {
    return _service.getStaticPages(authToken: authToken);
  }

  @override
  Future<StaticPageDetailResponse> getStaticPageDetail({
    required String id,
    String? authToken,
  }) {
    return _service.getStaticPageDetail(id: id, authToken: authToken);
  }
}

