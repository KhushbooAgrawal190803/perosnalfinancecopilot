import 'dart:io';
import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';
import 'package:finance_copilot/data/models/transaction_model.dart';
import 'package:finance_copilot/data/models/budget_model.dart';
import 'package:finance_copilot/data/models/user_model.dart';

part 'api_client.g.dart';

@RestApi()
abstract class ApiClient {
  factory ApiClient(Dio dio, {String baseUrl}) = _ApiClient;

  // Auth
  @POST('/v1/auth/signup')
  Future<UserModel> signup(@Body() Map<String, dynamic> data);

  @POST('/v1/auth/login')
  @FormUrlEncoded()
  Future<Map<String, dynamic>> login(
    @Field('email') String email,
    @Field('password') String password,
  );

  @GET('/v1/auth/me')
  Future<UserModel> getCurrentUser();

  // Upload
  @POST('/v1/upload/pdf')
  @MultiPart()
  Future<Map<String, dynamic>> uploadPdf(@Part() MultipartFile file);

  @POST('/v1/upload/image')
  @MultiPart()
  Future<Map<String, dynamic>> uploadImage(@Part() MultipartFile file);

  // Transactions
  @POST('/v1/transactions/import')
  Future<List<TransactionModel>> importTransactions(@Body() Map<String, dynamic> data);

  @GET('/v1/transactions')
  Future<List<TransactionModel>> getTransactions({
    @Query('limit') int? limit,
    @Query('offset') int? offset,
    @Query('month') String? month,
    @Query('category') String? category,
  });

  @PATCH('/v1/transactions/{id}/category')
  Future<Map<String, dynamic>> updateTransactionCategory(
    @Path('id') String id,
    @Body() Map<String, dynamic> data,
  );

  // AI
  @POST('/v1/ai/query')
  Future<Map<String, dynamic>> queryAI(@Body() Map<String, dynamic> data);

  @POST('/v1/ai/insights')
  Future<Map<String, dynamic>> getInsights(@Query('month') String month);

  // Budgets
  @POST('/v1/budgets')
  Future<BudgetModel> createBudget(@Body() Map<String, dynamic> data);

  @GET('/v1/budgets')
  Future<List<BudgetModel>> getBudgets(@Query('month') String? month);

  @GET('/v1/budgets/progress')
  Future<Map<String, dynamic>> getBudgetProgress(@Query('month') String month);
}

