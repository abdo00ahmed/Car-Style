// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:motory_project/features/feat_add_to_cart/presentation/view_model/add_to_cart_cubit.dart'
    as _i926;
import 'package:motory_project/features/feat_admin_screens/data/data_source/service_data_source.dart'
    as _i721;
import 'package:motory_project/features/feat_admin_screens/data/firestore/service_firestore.dart'
    as _i80;
import 'package:motory_project/features/feat_admin_screens/data/repository/service_repo.dart'
    as _i204;
import 'package:motory_project/features/feat_admin_screens/domain/data_source/service_data_source_abst.dart'
    as _i823;
import 'package:motory_project/features/feat_admin_screens/domain/repository/service_repo_abst.dart'
    as _i1010;
import 'package:motory_project/features/feat_admin_screens/domain/use_case/add_service_use_case.dart'
    as _i256;
import 'package:motory_project/features/feat_admin_screens/domain/use_case/delete_service_use_case.dart'
    as _i131;
import 'package:motory_project/features/feat_admin_screens/domain/use_case/get_all_services_use_case.dart'
    as _i411;
import 'package:motory_project/features/feat_admin_screens/domain/use_case/update_service_use_case.dart'
    as _i983;
import 'package:motory_project/features/feat_admin_screens/presentation/view_model/service_cubit.dart'
    as _i906;
import 'package:motory_project/features/feat_authentication/data/data_source/data_source.dart'
    as _i252;
import 'package:motory_project/features/feat_authentication/data/fire_auth/login_with_email_and_password.dart'
    as _i987;
import 'package:motory_project/features/feat_authentication/data/repo/repo.dart'
    as _i778;
import 'package:motory_project/features/feat_authentication/domain/data_source_abst/data_source_abst.dart'
    as _i1011;
import 'package:motory_project/features/feat_authentication/domain/repo_abst/repo_abst.dart'
    as _i652;
import 'package:motory_project/features/feat_authentication/domain/use_case/login_use_case.dart'
    as _i340;
import 'package:motory_project/features/feat_authentication/domain/use_case/logout_use_case.dart'
    as _i413;
import 'package:motory_project/features/feat_authentication/presentation/view_model/login_cubit.dart'
    as _i982;
import 'package:motory_project/features/feat_chatting/data/data_source/chatting_data_source.dart'
    as _i69;
import 'package:motory_project/features/feat_chatting/data/firebase/chatting_firebase.dart'
    as _i517;
import 'package:motory_project/features/feat_chatting/data/repo/chatting_repo.dart'
    as _i334;
import 'package:motory_project/features/feat_chatting/domain/data_source_abst/chatting_data_source_abst.dart'
    as _i247;
import 'package:motory_project/features/feat_chatting/domain/rebo_abst/chatting_repo_abst.dart'
    as _i701;
import 'package:motory_project/features/feat_chatting/domain/use_cases/delete_message_use_case.dart'
    as _i1018;
import 'package:motory_project/features/feat_chatting/domain/use_cases/get_messages_by_ticket_id_use_case.dart'
    as _i523;
import 'package:motory_project/features/feat_chatting/domain/use_cases/send_message_use_case.dart'
    as _i107;
import 'package:motory_project/features/feat_chatting/domain/use_cases/update_message_status_use_case.dart'
    as _i369;
import 'package:motory_project/features/feat_chatting/presentation/model_view/chatting_cubit.dart'
    as _i1021;
import 'package:motory_project/features/feat_customer_screens/data/api/create_order_api.dart'
    as _i895;
import 'package:motory_project/features/feat_customer_screens/data/data_source/order_data_source.dart'
    as _i798;
import 'package:motory_project/features/feat_customer_screens/data/order_firestore/order_firestore.dart'
    as _i142;
import 'package:motory_project/features/feat_customer_screens/data/repository/order_repo.dart'
    as _i655;
import 'package:motory_project/features/feat_customer_screens/domain/data_source/order_data_source_abst.dart'
    as _i365;
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/add_order_use_case.dart'
    as _i216;
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/cancel_order_use_case.dart'
    as _i151;
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/get_all_orders_use_case.dart'
    as _i174;
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/update_mechanic_use_case.dart'
    as _i877;
import 'package:motory_project/features/feat_customer_screens/domain/order_use_case/update_order_use_case.dart'
    as _i336;
import 'package:motory_project/features/feat_customer_screens/domain/repository/order_repo_abst.dart'
    as _i431;
import 'package:motory_project/features/feat_customer_screens/presentation/view_model/order_cubit.dart'
    as _i487;
import 'package:motory_project/features/feat_customer_service_screens/data/data_source/tickets_data_source.dart'
    as _i240;
import 'package:motory_project/features/feat_customer_service_screens/data/firebase/customer_service_firebase.dart'
    as _i680;
import 'package:motory_project/features/feat_customer_service_screens/data/repo/tickets_repo.dart'
    as _i952;
import 'package:motory_project/features/feat_customer_service_screens/domain/data_source_abst/data_source_abst.dart'
    as _i377;
import 'package:motory_project/features/feat_customer_service_screens/domain/repo_abst/tickets_repo_abst.dart'
    as _i107;
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/add_ticket_usecase.dart'
    as _i31;
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/delete_ticket_usecase.dart'
    as _i908;
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/get_all_tickets_usecase.dart'
    as _i754;
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/get_tickets_by_agent_usecase.dart'
    as _i43;
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/get_tickets_by_customer_usecase.dart'
    as _i962;
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/get_tickets_by_status_usecase.dart'
    as _i179;
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/update_ticket_agent_usecase.dart'
    as _i1025;
import 'package:motory_project/features/feat_customer_service_screens/domain/use_cases/update_ticket_status_usecase.dart'
    as _i607;
import 'package:motory_project/features/feat_customer_service_screens/presentation/model_view/tickets_cubit.dart'
    as _i862;
import 'package:motory_project/features/feat_notification/data/api/send_notification_request_api.dart'
    as _i127;
import 'package:motory_project/features/feat_notification/data/cloud_messaging.dart'
    as _i146;
import 'package:motory_project/features/feat_payment/data/api/check_status_api.dart'
    as _i186;
import 'package:motory_project/features/feat_payment/data/api/create_payment_api.dart'
    as _i517;
import 'package:motory_project/features/feat_payment/data/api/refund_api.dart'
    as _i577;
import 'package:motory_project/features/feat_payment/data/api/refund_request_api.dart'
    as _i587;
import 'package:motory_project/features/feat_payment/data/data_source/payment_data_source.dart'
    as _i298;
import 'package:motory_project/features/feat_payment/data/repo/payment_repo.dart'
    as _i452;
import 'package:motory_project/features/feat_payment/domain/data_source/payment_data_source_abst.dart'
    as _i227;
import 'package:motory_project/features/feat_payment/domain/repo/payment_repo_abst.dart'
    as _i519;
import 'package:motory_project/features/feat_payment/domain/use%20cases/check_status_use_case.dart'
    as _i780;
import 'package:motory_project/features/feat_payment/domain/use%20cases/payment_use_case.dart'
    as _i182;
import 'package:motory_project/features/feat_payment/domain/use%20cases/refund_request_use_case.dart'
    as _i844;
import 'package:motory_project/features/feat_payment/domain/use%20cases/refund_use_case.dart'
    as _i804;
import 'package:motory_project/features/feat_payment/presentation/view_model/payment_cubit.dart'
    as _i383;
import 'package:motory_project/features/feature_reset_password/data/data_source/reset_password_by_link_data_source.dart'
    as _i218;
import 'package:motory_project/features/feature_reset_password/data/firebase/reset_password_by_link.dart'
    as _i985;
import 'package:motory_project/features/feature_reset_password/data/repo/reset_password_repo_imp.dart'
    as _i586;
import 'package:motory_project/features/feature_reset_password/domain/repository/reset_password_data_source_abst.dart'
    as _i108;
import 'package:motory_project/features/feature_reset_password/domain/repository/reset_password_repo_abst.dart'
    as _i1022;
import 'package:motory_project/features/feature_reset_password/domain/use_case/reset_password_use_case.dart'
    as _i573;
import 'package:motory_project/features/feature_reset_password/presentation/view_model/reset_cubit.dart'
    as _i216;
import 'package:motory_project/features/register_feature/data/data_source/register_data_source.dart'
    as _i480;
import 'package:motory_project/features/register_feature/data/firebase/register_firebase.dart'
    as _i932;
import 'package:motory_project/features/register_feature/data/repo/register_repository.dart'
    as _i1064;
import 'package:motory_project/features/register_feature/domain/repository/register_data_source_abst.dart'
    as _i864;
import 'package:motory_project/features/register_feature/domain/repository/register_repository_abst.dart'
    as _i954;
import 'package:motory_project/features/register_feature/domain/use_case/confirm_user_email_use_case.dart'
    as _i721;
import 'package:motory_project/features/register_feature/domain/use_case/delete_user_use_case.dart'
    as _i978;
import 'package:motory_project/features/register_feature/domain/use_case/get_all_users_use_case.dart'
    as _i408;
import 'package:motory_project/features/register_feature/domain/use_case/get_user_by_role_use_case.dart'
    as _i856;
import 'package:motory_project/features/register_feature/domain/use_case/register_use_case.dart'
    as _i886;
import 'package:motory_project/features/register_feature/domain/use_case/send_verification_email_use_case.dart'
    as _i489;
import 'package:motory_project/features/register_feature/domain/use_case/update_user_ban_use_case.dart'
    as _i472;
import 'package:motory_project/features/register_feature/domain/use_case/update_user_role_use_case.dart'
    as _i787;
import 'package:motory_project/features/register_feature/presentation/view_model/register_cubit.dart'
    as _i687;
import 'package:motory_project/features/roadside_assistance/data/api/roadside_request_api.dart'
    as _i642;
import 'package:motory_project/features/roadside_assistance/data/data_source/roadside_data_source.dart'
    as _i390;
import 'package:motory_project/features/roadside_assistance/data/repo/roadside_repo.dart'
    as _i297;
import 'package:motory_project/features/roadside_assistance/domain/data_source/roadside_data_source_abst.dart'
    as _i663;
import 'package:motory_project/features/roadside_assistance/domain/repo/roadside_repo_abst.dart'
    as _i955;
import 'package:motory_project/features/roadside_assistance/domain/use_cases/roadside_request_use_case.dart'
    as _i526;
import 'package:motory_project/features/roadside_assistance/presentation/view_model/roadside_cubit.dart'
    as _i642;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  _i174.GetIt init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    gh.factory<_i80.ServiceFirestore>(() => _i80.ServiceFirestore());
    gh.factory<_i987.LoginWithEmailAndPassword>(
      () => _i987.LoginWithEmailAndPassword(),
    );
    gh.factory<_i517.MessagesFirebase>(() => _i517.MessagesFirebase());
    gh.factory<_i895.CreateOrderApi>(() => _i895.CreateOrderApi());
    gh.factory<_i142.OrderFirestore>(() => _i142.OrderFirestore());
    gh.factory<_i680.CustomerServiceFirebase>(
      () => _i680.CustomerServiceFirebase(),
    );
    gh.factory<_i127.SendNotificationRequestApi>(
      () => _i127.SendNotificationRequestApi(),
    );
    gh.factory<_i186.CheckStatusApi>(() => _i186.CheckStatusApi());
    gh.factory<_i517.CreatePaymentApi>(() => _i517.CreatePaymentApi());
    gh.factory<_i577.RefundApi>(() => _i577.RefundApi());
    gh.factory<_i587.RefundRequestApi>(() => _i587.RefundRequestApi());
    gh.factory<_i985.ResetPasswordByLink>(() => _i985.ResetPasswordByLink());
    gh.factory<_i932.FirebaseFirestoreDatabase>(
      () => _i932.FirebaseFirestoreDatabase(),
    );
    gh.factory<_i642.RoadsideRequestApi>(() => _i642.RoadsideRequestApi());
    gh.lazySingleton<_i146.CloudMessaging>(() => _i146.CloudMessaging());
    gh.factory<_i864.RegisterDataSourceAbst>(
      () => _i480.RegisterDataSource(gh<_i932.FirebaseFirestoreDatabase>()),
    );
    gh.factory<_i227.PaymentDataSourceAbst>(
      () => _i298.PaymentDataSource(
        createPaymentApi: gh<_i517.CreatePaymentApi>(),
        refundApi: gh<_i577.RefundApi>(),
        refundRequestApi: gh<_i587.RefundRequestApi>(),
        checkStatusApi: gh<_i186.CheckStatusApi>(),
      ),
    );
    gh.factory<_i377.TicketDataSourceAbstract>(
      () => _i240.TicketsDataSource(gh<_i680.CustomerServiceFirebase>()),
    );
    gh.factory<_i823.ServiceDataSourceAbst>(
      () => _i721.ServiceDataSource(
        serviceFirestore: gh<_i80.ServiceFirestore>(),
      ),
    );
    gh.factory<_i247.ChattingDataSourceAbst>(
      () => _i69.ChattingDataSource(gh<_i517.MessagesFirebase>()),
    );
    gh.factory<_i663.RoadsideDataSourceAbst>(
      () => _i390.RoadsideDataSource(gh<_i642.RoadsideRequestApi>()),
    );
    gh.factory<_i1010.ServiceRepoAbst>(
      () => _i204.ServiceRepo(
        serviceDataSource: gh<_i823.ServiceDataSourceAbst>(),
      ),
    );
    gh.factory<_i701.ChattingRepoAbst>(
      () => _i334.ChattingRepo(gh<_i247.ChattingDataSourceAbst>()),
    );
    gh.factory<_i954.RegisterRepositoryAbst>(
      () => _i1064.RegisterRepository(gh<_i864.RegisterDataSourceAbst>()),
    );
    gh.factory<_i108.ResetPasswordDataSourceAbst>(
      () =>
          _i218.ResetPasswordByLinkDataSource(gh<_i985.ResetPasswordByLink>()),
    );
    gh.factory<_i107.TicketsRepoAbst>(
      () => _i952.TicketsRepo(gh<_i377.TicketDataSourceAbstract>()),
    );
    gh.factory<_i1018.DeleteMessageUseCase>(
      () => _i1018.DeleteMessageUseCase(gh<_i701.ChattingRepoAbst>()),
    );
    gh.factory<_i523.GetMessagesByTicketIdUseCase>(
      () => _i523.GetMessagesByTicketIdUseCase(gh<_i701.ChattingRepoAbst>()),
    );
    gh.factory<_i107.SendMessageUseCase>(
      () => _i107.SendMessageUseCase(gh<_i701.ChattingRepoAbst>()),
    );
    gh.factory<_i369.UpdateMessageStatusUseCase>(
      () => _i369.UpdateMessageStatusUseCase(gh<_i701.ChattingRepoAbst>()),
    );
    gh.factory<_i1021.ChattingCubit>(
      () => _i1021.ChattingCubit(
        gh<_i523.GetMessagesByTicketIdUseCase>(),
        gh<_i107.SendMessageUseCase>(),
        gh<_i1018.DeleteMessageUseCase>(),
        gh<_i369.UpdateMessageStatusUseCase>(),
        gh<_i127.SendNotificationRequestApi>(),
      ),
    );
    gh.factory<_i955.RoadsideRepoAbst>(
      () => _i297.RoadsideRepo(gh<_i663.RoadsideDataSourceAbst>()),
    );
    gh.factory<_i365.OrderDataSourceAbst>(
      () => _i798.OrderDataSource(
        orderFirestore: gh<_i142.OrderFirestore>(),
        createOrderApi: gh<_i895.CreateOrderApi>(),
      ),
    );
    gh.factory<_i926.CartCubit>(
      () => _i926.CartCubit(api: gh<_i895.CreateOrderApi>()),
    );
    gh.factory<_i519.PaymentRepoAbst>(
      () => _i452.PaymentRepo(gh<_i227.PaymentDataSourceAbst>()),
    );
    gh.factory<_i978.DeleteUserUseCase>(
      () => _i978.DeleteUserUseCase(gh<_i954.RegisterRepositoryAbst>()),
    );
    gh.factory<_i408.GetAllUsersUseCase>(
      () => _i408.GetAllUsersUseCase(gh<_i954.RegisterRepositoryAbst>()),
    );
    gh.factory<_i856.GetUserByRoleUseCase>(
      () => _i856.GetUserByRoleUseCase(gh<_i954.RegisterRepositoryAbst>()),
    );
    gh.factory<_i886.RegisterUseCase>(
      () => _i886.RegisterUseCase(gh<_i954.RegisterRepositoryAbst>()),
    );
    gh.factory<_i472.UpdateUserBanUseCase>(
      () => _i472.UpdateUserBanUseCase(gh<_i954.RegisterRepositoryAbst>()),
    );
    gh.factory<_i787.UpdateUserRoleUseCase>(
      () => _i787.UpdateUserRoleUseCase(gh<_i954.RegisterRepositoryAbst>()),
    );
    gh.factory<_i1011.LoginDataSourceAbst>(
      () => _i252.DataSource(
        loginWithEmailAndPassword: gh<_i987.LoginWithEmailAndPassword>(),
      ),
    );
    gh.factory<_i526.RoadsideRequestUseCase>(
      () => _i526.RoadsideRequestUseCase(gh<_i955.RoadsideRepoAbst>()),
    );
    gh.factory<_i31.AddTicketUseCase>(
      () => _i31.AddTicketUseCase(gh<_i107.TicketsRepoAbst>()),
    );
    gh.factory<_i908.DeleteTicketUseCase>(
      () => _i908.DeleteTicketUseCase(gh<_i107.TicketsRepoAbst>()),
    );
    gh.factory<_i754.GetAllTicketsUseCase>(
      () => _i754.GetAllTicketsUseCase(gh<_i107.TicketsRepoAbst>()),
    );
    gh.factory<_i43.GetTicketsByAgentUseCase>(
      () => _i43.GetTicketsByAgentUseCase(gh<_i107.TicketsRepoAbst>()),
    );
    gh.factory<_i962.GetTicketsByCustomerUseCase>(
      () => _i962.GetTicketsByCustomerUseCase(gh<_i107.TicketsRepoAbst>()),
    );
    gh.factory<_i179.GetTicketsByStatusUseCase>(
      () => _i179.GetTicketsByStatusUseCase(gh<_i107.TicketsRepoAbst>()),
    );
    gh.factory<_i1025.UpdateTicketAgentUseCase>(
      () => _i1025.UpdateTicketAgentUseCase(gh<_i107.TicketsRepoAbst>()),
    );
    gh.factory<_i607.UpdateTicketStatusUseCase>(
      () => _i607.UpdateTicketStatusUseCase(gh<_i107.TicketsRepoAbst>()),
    );
    gh.factory<_i780.CheckStatusUseCase>(
      () => _i780.CheckStatusUseCase(gh<_i519.PaymentRepoAbst>()),
    );
    gh.factory<_i182.PaymentUseCase>(
      () => _i182.PaymentUseCase(gh<_i519.PaymentRepoAbst>()),
    );
    gh.factory<_i844.RefundRequestUseCase>(
      () => _i844.RefundRequestUseCase(gh<_i519.PaymentRepoAbst>()),
    );
    gh.factory<_i804.RefundUseCase>(
      () => _i804.RefundUseCase(gh<_i519.PaymentRepoAbst>()),
    );
    gh.factory<_i431.OrderRepoAbst>(
      () =>
          _i655.OrderRepo(orderDataSourceAbst: gh<_i365.OrderDataSourceAbst>()),
    );
    gh.factory<_i642.RoadsideCubit>(
      () => _i642.RoadsideCubit(gh<_i526.RoadsideRequestUseCase>()),
    );
    gh.factory<_i652.LoginRepoAbst>(
      () => _i778.LoginRepo(
        loginDataSourceAbst: gh<_i1011.LoginDataSourceAbst>(),
      ),
    );
    gh.factory<_i256.AddServiceUseCase>(
      () => _i256.AddServiceUseCase(repository: gh<_i1010.ServiceRepoAbst>()),
    );
    gh.factory<_i131.DeleteServiceUseCase>(
      () =>
          _i131.DeleteServiceUseCase(repository: gh<_i1010.ServiceRepoAbst>()),
    );
    gh.factory<_i411.GetAllServicesUseCase>(
      () =>
          _i411.GetAllServicesUseCase(repository: gh<_i1010.ServiceRepoAbst>()),
    );
    gh.factory<_i983.UpdateServiceUseCase>(
      () =>
          _i983.UpdateServiceUseCase(repository: gh<_i1010.ServiceRepoAbst>()),
    );
    gh.factory<_i721.ConfirmUserEmailUseCase>(
      () => _i721.ConfirmUserEmailUseCase(gh<_i954.RegisterRepositoryAbst>()),
    );
    gh.factory<_i489.SendVerificationEmailUseCase>(
      () => _i489.SendVerificationEmailUseCase(
        gh<_i954.RegisterRepositoryAbst>(),
      ),
    );
    gh.factory<_i1022.ResetPasswordRepoAbst>(
      () => _i586.ResetPasswordRepoImp(gh<_i108.ResetPasswordDataSourceAbst>()),
    );
    gh.factory<_i383.PaymentCubit>(
      () => _i383.PaymentCubit(
        gh<_i780.CheckStatusUseCase>(),
        gh<_i182.PaymentUseCase>(),
        gh<_i804.RefundUseCase>(),
        gh<_i844.RefundRequestUseCase>(),
      ),
    );
    gh.factory<_i340.LoginUseCase>(
      () => _i340.LoginUseCase(loginRepoAbst: gh<_i652.LoginRepoAbst>()),
    );
    gh.factory<_i413.LogoutUseCase>(
      () => _i413.LogoutUseCase(loginRepoAbst: gh<_i652.LoginRepoAbst>()),
    );
    gh.factory<_i906.ServiceCubit>(
      () => _i906.ServiceCubit(
        gh<_i256.AddServiceUseCase>(),
        gh<_i411.GetAllServicesUseCase>(),
        gh<_i983.UpdateServiceUseCase>(),
        gh<_i131.DeleteServiceUseCase>(),
      ),
    );
    gh.factory<_i862.TicketsCubit>(
      () => _i862.TicketsCubit(
        gh<_i31.AddTicketUseCase>(),
        gh<_i908.DeleteTicketUseCase>(),
        gh<_i754.GetAllTicketsUseCase>(),
        gh<_i43.GetTicketsByAgentUseCase>(),
        gh<_i962.GetTicketsByCustomerUseCase>(),
        gh<_i179.GetTicketsByStatusUseCase>(),
        gh<_i1025.UpdateTicketAgentUseCase>(),
        gh<_i607.UpdateTicketStatusUseCase>(),
        gh<_i127.SendNotificationRequestApi>(),
      ),
    );
    gh.factory<_i216.AddOrderUseCase>(
      () => _i216.AddOrderUseCase(orderRepoAbst: gh<_i431.OrderRepoAbst>()),
    );
    gh.factory<_i151.CancelOrderUseCase>(
      () => _i151.CancelOrderUseCase(orderRepoAbst: gh<_i431.OrderRepoAbst>()),
    );
    gh.factory<_i174.GetAllOrdersUseCase>(
      () => _i174.GetAllOrdersUseCase(orderRepoAbst: gh<_i431.OrderRepoAbst>()),
    );
    gh.factory<_i877.UpdateMechanicUseCase>(
      () =>
          _i877.UpdateMechanicUseCase(orderRepoAbst: gh<_i431.OrderRepoAbst>()),
    );
    gh.factory<_i336.UpdateOrderUseCase>(
      () => _i336.UpdateOrderUseCase(orderRepoAbst: gh<_i431.OrderRepoAbst>()),
    );
    gh.factory<_i687.RegisterCubit>(
      () => _i687.RegisterCubit(
        gh<_i886.RegisterUseCase>(),
        gh<_i408.GetAllUsersUseCase>(),
        gh<_i856.GetUserByRoleUseCase>(),
        gh<_i787.UpdateUserRoleUseCase>(),
        gh<_i472.UpdateUserBanUseCase>(),
        gh<_i978.DeleteUserUseCase>(),
        gh<_i127.SendNotificationRequestApi>(),
        gh<_i489.SendVerificationEmailUseCase>(),
      ),
    );
    gh.factory<_i573.ResetPasswordUseCase>(
      () => _i573.ResetPasswordUseCase(gh<_i1022.ResetPasswordRepoAbst>()),
    );
    gh.factory<_i216.ResetCubit>(
      () => _i216.ResetCubit(gh<_i573.ResetPasswordUseCase>()),
    );
    gh.factory<_i487.OrderCubit>(
      () => _i487.OrderCubit(
        gh<_i216.AddOrderUseCase>(),
        gh<_i151.CancelOrderUseCase>(),
        gh<_i174.GetAllOrdersUseCase>(),
        gh<_i336.UpdateOrderUseCase>(),
        gh<_i877.UpdateMechanicUseCase>(),
        gh<_i127.SendNotificationRequestApi>(),
      ),
    );
    gh.factory<_i982.LoginCupit>(
      () => _i982.LoginCupit(
        gh<_i340.LoginUseCase>(),
        gh<_i146.CloudMessaging>(),
        gh<_i413.LogoutUseCase>(),
        gh<_i721.ConfirmUserEmailUseCase>(),
      ),
    );
    return this;
  }
}
