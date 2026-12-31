import 'package:dio/dio.dart';
import 'package:travel_app/core/network/base_repository.dart';
import 'package:travel_app/core/network/dio_client.dart';

class VendorkycApi extends BaseRepository {
  VendorkycApi([Dio? dio]) : _dio = dio ?? DioClient.dio;
  final Dio _dio;
}
