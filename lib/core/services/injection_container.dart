import 'dart:async';
import 'package:lazervault/src/generated/vendor_campaigns.pbgrpc.dart'
    as vendor_grpc;
import 'package:lazervault/src/features/vendor_campaigns/data/vendor_campaign_repository.dart';
import 'package:lazervault/src/features/vendor_campaigns/presentation/cubit/vendor_campaign_cubit.dart';
import 'package:lazervault/src/generated/ticketing.pbgrpc.dart'
    as ticketing_grpc;
import 'package:lazervault/src/features/ticketing/data/ticketing_repository.dart';
import 'package:lazervault/src/features/ticketing/presentation/cubit/ticketing_cubit.dart';

import 'package:get_it/get_it.dart';
import 'package:grpc/grpc.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:logger/logger.dart';
import 'package:lazervault/core/services/grpc_call_options_helper.dart';
import 'package:lazervault/src/features/funds_transfer/services/transfer_websocket_service.dart';
import 'package:lazervault/core/services/grpc_channel_factory.dart';
import 'package:lazervault/core/services/locale_manager.dart';
import 'package:lazervault/core/services/panic_balance_service.dart';
import 'package:lazervault/core/services/account_manager.dart';
import 'package:lazervault/core/services/push_notifications_service.dart';
import 'package:lazervault/src/features/notifications/data/notifications_remote_datasource.dart';
import 'package:lazervault/src/features/notifications/presentation/cubit/notification_badge_cubit.dart';
import 'package:lazervault/core/services/dashboard_state_manager.dart';
import 'package:lazervault/src/features/p2p_chat/services/p2p_chat_websocket_service.dart';
import 'package:lazervault/src/features/p2p_chat/data/datasources/p2p_chat_remote_datasource.dart';
import 'package:lazervault/src/features/p2p_chat/data/repositories/p2p_chat_repository_impl.dart';
import 'package:lazervault/src/features/p2p_chat/domain/repositories/p2p_chat_repository.dart';
import 'package:lazervault/src/features/p2p_chat/presentation/cubit/p2p_chat_cubit.dart';
import 'package:lazervault/src/features/p2p_chat/presentation/cubit/p2p_conversations_cubit.dart';
import 'package:lazervault/core/services/secure_storage_service.dart';
import 'package:lazervault/core/services/service_order_service.dart';
import 'package:lazervault/core/services/service_usage_service.dart';
import 'package:lazervault/core/services/voice_biometrics_service.dart';
import 'package:lazervault/core/services/app_update_service.dart';
import 'package:lazervault/core/services/app_patch_service.dart';
import 'package:lazervault/src/features/app_update/cubit/app_update_cubit.dart';
import 'package:lazervault/core/services/currency_sync_service.dart';
import 'package:lazervault/core/services/signup_state_service.dart';
import 'package:lazervault/core/services/device_service.dart';
import 'package:lazervault/core/services/dio_auth_interceptor.dart';
import 'package:device_info_plus/device_info_plus.dart';
import 'package:lazervault/core/types/recipient.dart' as core_recipient;
import 'package:lazervault/core/types/transaction.dart';
// Network Optimization: Cache & Offline Queue
import 'package:lazervault/core/cache/swr_cache_manager.dart';
import 'package:lazervault/core/offline/mutation_queue.dart';
import 'package:lazervault/core/offline/mutation_executor.dart';
import 'package:lazervault/core/offline/mutation.dart';
import 'package:lazervault/src/features/invoice/domain/entities/invoice_entity.dart';
import 'package:lazervault/src/generated/auth.pbgrpc.dart' as auth_proto;
// KYC RPCs now on AuthServiceClient — kyc.pbgrpc.dart no longer needed
import 'package:lazervault/src/features/transaction_pin/cubit/pin_management_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/phone_passcode_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/passcode_reset_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/email_verification_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/face_verification_cubit.dart';
import 'package:lazervault/src/features/authentication/data/repositories/auth_repository.dart';
import 'package:lazervault/src/features/authentication/domain/entities/user.dart';
import 'package:lazervault/src/features/authentication/domain/repositories/i_auth_repository.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/login_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/login_with_passcode_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/register_passcode_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/change_passcode_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/sign_in_with_apple_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/sign_in_with_google_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/sign_up_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/forgot_password_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/verify_email_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/resend_verification_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/reset_password_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/check_email_availability_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/register_face_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/verify_face_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/request_phone_verification_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/verify_phone_number_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/verify_identity_usecase.dart';
import 'package:lazervault/src/features/authentication/domain/usecases/validate_token_usecase.dart';
import 'package:lazervault/src/features/authentication/cubit/phone_verification_cubit.dart';
import 'package:lazervault/src/features/authentication/data/repositories/face_recognition_repository.dart';
import 'package:lazervault/src/features/statements/domain/repositories/i_statement_repository.dart';
import 'package:lazervault/src/features/statements/data/repositories/statement_repository_impl.dart';
import 'package:lazervault/src/features/statements/data/services/statement_file_service.dart';
import 'package:lazervault/src/features/statements/domain/usecases/download_statement_usecase.dart';
import 'package:lazervault/src/features/statements/domain/usecases/get_statement_history_usecase.dart';
import 'package:lazervault/src/features/statements/presentation/cubit/statement_cubit.dart';
import 'package:lazervault/src/features/referral/domain/repositories/i_referral_repository.dart';
import 'package:lazervault/src/features/referral/data/repositories/referral_repository_impl.dart';
import 'package:lazervault/src/features/referral/domain/usecases/get_country_reward_config_usecase.dart';
import 'package:lazervault/src/features/referral/domain/usecases/validate_referral_code_usecase.dart';
import 'package:lazervault/src/features/referral/domain/usecases/get_my_referral_code_usecase.dart';
import 'package:lazervault/src/features/referral/domain/usecases/get_my_referral_stats_usecase.dart';
import 'package:lazervault/src/features/referral/domain/usecases/get_my_referrals_usecase.dart';
import 'package:lazervault/src/features/referral/domain/usecases/get_referral_leaderboard_usecase.dart';
import 'package:lazervault/src/features/referral/domain/usecases/get_my_points_balance_usecase.dart';
import 'package:lazervault/src/features/referral/domain/usecases/get_my_points_history_usecase.dart';
import 'package:lazervault/src/features/referral/domain/usecases/get_points_config_usecase.dart';
import 'package:lazervault/src/features/referral/presentation/cubit/referral_cubit.dart';
import 'package:lazervault/src/generated/whatsapp.pbgrpc.dart';
import 'package:lazervault/src/features/whatsapp_banking/domain/repositories/i_whatsapp_repository.dart';
import 'package:lazervault/src/features/whatsapp_banking/data/repositories/whatsapp_repository_impl.dart';
import 'package:lazervault/src/features/whatsapp_banking/domain/usecases/get_link_status_usecase.dart';
import 'package:lazervault/src/features/whatsapp_banking/domain/usecases/initiate_linking_usecase.dart';
import 'package:lazervault/src/features/whatsapp_banking/domain/usecases/verify_linking_usecase.dart';
import 'package:lazervault/src/features/whatsapp_banking/domain/usecases/unlink_account_usecase.dart';
import 'package:lazervault/src/features/whatsapp_banking/domain/usecases/get_security_settings_usecase.dart';
import 'package:lazervault/src/features/whatsapp_banking/domain/usecases/update_security_settings_usecase.dart'
    as whatsapp_usecases;
import 'package:lazervault/src/features/whatsapp_banking/cubit/whatsapp_banking_cubit.dart';
import 'package:lazervault/src/features/channel_management/domain/repositories/i_channel_repository.dart';
import 'package:lazervault/src/features/channel_management/data/repositories/channel_repository_impl.dart';
import 'package:lazervault/src/features/channel_management/cubit/channel_management_cubit.dart';
import 'package:lazervault/src/features/authentication/domain/repositories/i_face_recognition_repository.dart';
import 'package:lazervault/src/features/authentication/presentation/views/email_sign_in_screen.dart';
import 'package:lazervault/src/features/social_linking/data/datasources/social_linking_grpc_datasource.dart';
import 'package:lazervault/src/features/social_linking/presentation/cubit/social_linking_cubit.dart';
import 'package:lazervault/core/services/endpoint_registry.dart';
import 'package:lazervault/src/features/profile/data/repositories/profile_repository.dart';
import 'package:lazervault/src/features/profile/data/services/profile_picture_upload_service.dart';
import 'package:lazervault/src/features/recipients/data/services/bank_scan_upload_service.dart';
import 'package:lazervault/src/features/profile/domain/repositories/i_profile_repository.dart';
import 'package:lazervault/src/features/profile/cubit/profile_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/withdrawal_cubit.dart';
import 'package:lazervault/src/features/recipients/data/models/recipient_model.dart';
import 'package:lazervault/src/features/recipients/presentation/cubit/recipient_cubit.dart';
import 'package:lazervault/src/features/recipients/domain/usecases/add_recipient_usecase.dart';
import 'package:lazervault/src/features/recipients/domain/usecases/get_recipients_usecase.dart';
import 'package:lazervault/src/features/recipients/domain/usecases/toggle_favorite_usecase.dart';
import 'package:lazervault/src/features/recipients/domain/usecases/update_alias_usecase.dart';
import 'package:lazervault/src/features/recipients/domain/usecases/delete_recipient_usecase.dart';
import 'package:lazervault/src/features/funds/cubit/deposit_cubit.dart';
import 'package:lazervault/src/features/funds/data/repositories/withdrawal_repository_impl.dart';
import 'package:lazervault/src/features/funds/domain/repositories/i_withdrawal_repository.dart';
import 'package:lazervault/src/features/funds/domain/services/pending_deposit.dart';
import 'package:lazervault/src/features/funds/presentation/view/withdraw_funds_screen.dart';
import 'package:lazervault/src/features/recipients/data/repositories/recipient_repository_impl.dart';
import 'package:lazervault/src/features/recipients/data/repositories/bank_repository.dart';
import 'package:lazervault/src/features/recipients/domain/repositories/i_recipient_repository.dart';
import 'package:lazervault/src/features/recipients/presentation/view/add_recipient_screen.dart';
import 'package:lazervault/src/features/voice_session/cubit/voice_session_cubit.dart';
import 'package:lazervault/src/features/voice_session/cubit/voice_chat_history_cubit.dart';
import 'package:lazervault/src/features/voice/cubit/voice_settings_cubit.dart';
import 'package:lazervault/src/features/voice/services/voice_settings_service.dart';
import 'package:lazervault/src/features/voice/services/voice_talk_mode_controller.dart';
import 'package:lazervault/src/features/voice_enrollment/cubit/voice_enrollment_cubit.dart';
import 'package:lazervault/src/features/transaction_pin/services/transaction_pin_service.dart';
import 'package:lazervault/src/features/transaction_pin/cubit/transaction_pin_cubit.dart';
// KYC Imports (gRPC-based - NO HTTP)
import 'package:lazervault/src/features/kyc/data/datasources/kyc_grpc_datasource.dart';
import 'package:lazervault/src/features/kyc/data/repositories/kyc_repository_impl.dart';
import 'package:lazervault/src/features/kyc/domain/repositories/kyc_repository.dart';
import 'package:lazervault/src/features/kyc/presentation/cubits/kyc_cubit.dart';
// End KYC Imports
// Virtual Account Imports
import 'package:lazervault/src/features/virtual_account/domain/repositories/i_virtual_account_repository.dart';
import 'package:lazervault/src/features/virtual_account/data/repositories/virtual_account_repository_impl.dart';
import 'package:lazervault/src/features/virtual_account/domain/usecases/create_virtual_account_usecase.dart';
import 'package:lazervault/src/features/virtual_account/domain/services/va_provisioning_service.dart';
import 'package:lazervault/src/features/fraud_detection/data/fraud_detection_service.dart';
import 'package:lazervault/src/features/kyc/data/services/prove_kyc_http_service.dart';
// End Virtual Account Imports
import 'package:lazervault/src/features/voice_enrollment/domain/repositories/voice_enrollment_repository.dart';
import 'package:lazervault/src/generated/recipient.pbgrpc.dart';
import 'package:lazervault/src/generated/banking.pbgrpc.dart' as banking_grpc;
import 'package:lazervault/src/features/card_acceptance/data/datasources/card_acceptance_data_source.dart';
import 'package:lazervault/src/generated/user.pbgrpc.dart' as user_grpc;
import 'package:lazervault/src/generated/transaction_pin.pbgrpc.dart';
import 'package:lazervault/src/generated/deposit.pbgrpc.dart';
import 'package:lazervault/src/generated/facial_recognition.pbgrpc.dart';
import 'package:lazervault/src/generated/contact_sync.pbgrpc.dart';
import 'package:lazervault/src/generated/group_account.pbgrpc.dart';
import 'package:lazervault/src/generated/referral.pbgrpc.dart';
import 'package:lazervault/src/generated/exchange.pbgrpc.dart';
import 'package:lazervault/src/generated/voice-biometrics.pbgrpc.dart';
import 'package:lazervault/src/generated/payments.pbgrpc.dart' as payments_grpc;
import 'package:lazervault/src/generated/statistics.pbgrpc.dart'
    as statistics_grpc;
// Account Actions Imports
import 'package:lazervault/src/features/account_actions/domain/repositories/i_account_actions_repository.dart';
import 'package:lazervault/src/features/account_actions/data/repositories/account_actions_repository_impl.dart';
import 'package:lazervault/src/features/account_actions/presentation/cubit/account_actions_cubit.dart';
// End Account Actions Imports
import 'package:lazervault/src/features/currency_exchange/data/repositories/exchange_repository_impl.dart';
import 'package:lazervault/src/features/currency_exchange/data/services/exchange_websocket_service.dart';
import 'package:lazervault/src/features/currency_exchange/data/services/report_issue_service.dart';
import 'package:lazervault/src/features/currency_exchange/data/services/transfer_requirements_service.dart';
import 'package:lazervault/core/services/reminder_status_service.dart';
import 'package:lazervault/src/features/currency_exchange/domain/exchange_feature_config.dart';
import 'package:lazervault/src/features/currency_exchange/domain/repositories/i_exchange_repository.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/cubit/exchange_cubit.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/cubit/dashboard_rates_cubit.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/cubit/exchange_prediction_cubit.dart';
import 'package:lazervault/src/features/currency_exchange/data/datasources/exchange_prediction_remote_data_source.dart';
import 'package:lazervault/src/features/voice_enrollment/data/voice_enrollment_repository_impl.dart';
import 'package:lazervault/src/features/presentation/views/cb_currency_exchange/cb_currency_exchange_screen.dart';
import 'package:lazervault/src/features/presentation/views/cb_currency_exchange/currency_deposit_screen.dart';
import 'package:lazervault/src/features/presentation/views/change_pin_screen.dart';
import 'package:lazervault/src/features/presentation/views/create_new_password_screen.dart';
import 'package:lazervault/src/features/presentation/views/enable_biometric_access_screen.dart';
import 'package:lazervault/src/features/presentation/views/face_scan_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/facial_login_screen.dart';
import 'package:lazervault/src/features/presentation/views/facial_biometric_verification_screen.dart';
import 'package:lazervault/src/features/presentation/views/flights/flights_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/deposit_funds_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/send_funds/initiate_send_funds_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/send_funds/transfer_processing_screen.dart';
import 'package:lazervault/src/features/send_funds/presentation/chatbot_transfer_screen.dart';
import 'package:lazervault/src/features/presentation/views/languages_screen.dart';
import 'package:lazervault/src/features/presentation/views/my_account_screen.dart';
import 'package:lazervault/src/features/presentation/views/password_recovery_screen.dart';
import 'package:lazervault/src/features/presentation/views/camera_scan_screen.dart';
import 'package:lazervault/src/features/presentation/views/dashboard/dashboard_screen.dart';
import 'package:lazervault/src/features/presentation/views/input_pin_screen.dart';
import 'package:lazervault/src/features/presentation/views/new_card_screen.dart';
import 'package:lazervault/src/features/presentation/views/review_funds_transfer_screen.dart';
import 'package:lazervault/src/features/presentation/views/select_country_screen.dart';
import 'package:lazervault/src/features/recipients/presentation/view/select_recipient_screen.dart';
import 'package:lazervault/src/features/presentation/views/send_fund_receipt_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/send_funds/transfer_proof_screen.dart';
import 'package:lazervault/src/features/presentation/views/set_fingerprint_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/passcode_sign_in_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/sign_up_screen.dart';
import 'package:lazervault/src/features/presentation/views/upload_image_scren.dart';
import 'package:lazervault/src/generated/withdraw.pbgrpc.dart';

import 'package:lazervault/src/features/funds/data/datasources/payments_transfer_data_source.dart';
import 'package:lazervault/src/features/funds/cubit/transfer_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/transfer_prediction_cubit.dart';

// Batch Transfer imports
import 'package:lazervault/src/features/funds/data/datasources/batch_transfer_remote_data_source.dart';
import 'package:lazervault/src/features/funds/data/repositories/batch_transfer_repository_impl.dart';
import 'package:lazervault/src/features/funds/domain/repositories/i_batch_transfer_repository.dart';
import 'package:lazervault/src/features/funds/domain/usecases/initiate_batch_transfer_usecase.dart';
import 'package:lazervault/src/features/funds/cubit/batch_transfer_cubit.dart';
import 'package:lazervault/src/features/funds/data/datasources/saved_batch_remote_data_source.dart';
import 'package:lazervault/src/features/funds/data/repositories/saved_batch_repository_impl.dart';
import 'package:lazervault/src/features/funds/domain/repositories/i_saved_batch_repository.dart';
import 'package:lazervault/src/features/funds/cubit/saved_batches_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/saved_batch_detail_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/batch_receipt_cubit.dart';
import 'package:lazervault/src/generated/payments_saved_batches.pbgrpc.dart'
    as saved_batches_grpc;

// Recurring Transfer imports
import 'package:lazervault/src/features/funds/data/datasources/recurring_transfer_data_source.dart';
import 'package:lazervault/src/features/funds/data/repositories/recurring_transfer_repository_impl.dart';
import 'package:lazervault/src/features/funds/cubit/recurring_transfer_cubit.dart';

import '../../src/features/authentication/data/datasources/authentication_remote_data_source.dart';
import 'package:lazervault/src/features/funds/data/repositories/deposit_repository_impl.dart';
import 'package:lazervault/src/features/funds/domain/repositories/i_deposit_repository.dart';
import 'package:lazervault/src/features/funds/domain/usecases/initiate_deposit_usecase.dart';
import 'package:lazervault/src/features/account_cards_summary/cubit/account_cards_summary_cubit.dart';
import 'package:lazervault/src/features/account_cards_summary/cubit/balance_websocket_cubit.dart';
import 'package:lazervault/src/features/account_cards_summary/services/balance_websocket_service.dart';
import 'package:lazervault/src/features/banking/services/banking_websocket_service.dart';
import 'package:lazervault/src/features/account_cards_summary/data/repositories/account_summary_repository_impl.dart';
import 'package:lazervault/src/features/account_cards_summary/domain/repositories/i_account_summary_repository.dart';
import 'package:lazervault/src/features/account_cards_summary/domain/usecases/get_account_summaries_usecase.dart';
import 'package:lazervault/src/generated/account.pbgrpc.dart' as account_grpc;
import 'package:lazervault/src/generated/accounts.pbgrpc.dart' as accounts_grpc;
import 'package:lazervault/src/generated/multi_country.pbgrpc.dart'
    as multi_country_grpc;
import 'package:lazervault/src/features/multi_country/domain/repositories/i_multi_country_repository.dart';
import 'package:lazervault/src/features/multi_country/data/repositories/multi_country_repository_impl.dart';
import 'package:lazervault/src/features/multi_country/cubit/multi_country_cubit.dart';
import 'package:lazervault/src/features/funds/domain/usecases/initiate_withdrawal_usecase.dart';

// Open Banking (Mono) Imports
import 'package:lazervault/src/features/open_banking/cubit/open_banking_cubit.dart';
import 'package:lazervault/src/features/open_banking/data/datasources/open_banking_remote_datasource.dart';
import 'package:lazervault/src/features/open_banking/data/datasources/open_banking_grpc_datasource.dart';
import 'package:lazervault/src/features/impersonation/data/impersonation_service.dart';
import 'package:lazervault/src/features/impersonation/presentation/impersonation_session.dart';
import 'package:lazervault/src/features/open_banking/data/datasources/credit_score_ai_service.dart';

// Card Settings Imports
import 'package:lazervault/src/features/card_settings/data/repositories/card_settings_repository_impl.dart';
import 'package:lazervault/src/features/card_settings/domain/repositories/i_card_settings_repository.dart';
import 'package:lazervault/src/features/card_settings/domain/usecases/get_account_details_usecase.dart';
import 'package:lazervault/src/features/card_settings/domain/usecases/update_security_settings_usecase.dart';
import 'package:lazervault/src/features/card_settings/domain/usecases/update_account_status_usecase.dart';
import 'package:lazervault/src/features/card_settings/cubit/card_settings_cubit.dart';
// End Card Settings Imports

// AI Chat Imports
import 'package:lazervault/src/generated/ai_chat.pbgrpc.dart';
import 'package:lazervault/src/features/ai_chats/data/datasources/http_ai_chat_datasource.dart';
import 'package:lazervault/src/features/ai_chats/data/datasources/grpc_ai_chat_service.dart';
import 'package:lazervault/src/features/ai_chats/data/repository/ai_chat_repository_impl.dart';
import 'package:lazervault/src/features/ai_chats/domain/repositories/i_ai_chat_repository.dart';
import 'package:lazervault/src/features/ai_chats/domain/usecases/process_ai_chat_usecase.dart';
import 'package:lazervault/src/features/ai_chats/cubit/ai_chat_cubit.dart';
import 'package:lazervault/src/features/ai_chats/domain/usecases/get_ai_chat_history_usecase.dart';
// End AI Chat Imports

// General Chat Imports
import 'package:lazervault/src/features/microservice_chat/presentation/screen/general_chat_screen.dart';
import 'package:lazervault/src/features/microservice_chat/cubit/general_chat_cubit.dart';
import 'package:lazervault/src/features/microservice_chat/domain/usecases/send_general_chat_message_usecase.dart';
import 'package:lazervault/src/features/microservice_chat/data/repositories/general_chat_repository_impl.dart';
import 'package:lazervault/src/features/microservice_chat/data/datasources/http_general_chat_datasource.dart';
// End General Chat Imports

// Microservice Chat Imports (per-service bottom sheet chat)
import 'package:lazervault/src/features/microservice_chat/data/datasources/http_microservice_chat_datasource.dart';
import 'package:lazervault/src/features/microservice_chat/data/repositories/microservice_chat_repository_impl.dart';
import 'package:lazervault/src/features/microservice_chat/domain/repositories/microservice_chat_repository.dart';
import 'package:lazervault/src/features/microservice_chat/domain/usecases/send_microservice_chat_message_usecase.dart';
import 'package:lazervault/src/features/microservice_chat/domain/usecases/load_microservice_chat_history_usecase.dart';
import 'package:lazervault/src/features/microservice_chat/data/datasources/grpc_direct_chat_datasource.dart';
import 'package:lazervault/src/features/microservice_chat/domain/usecases/send_direct_chat_message_usecase.dart';
import 'package:lazervault/src/features/microservice_chat/domain/usecases/load_direct_chat_history_usecase.dart';

// Multi-tab chat sessions (ChatGPT-style drawer)
import 'package:lazervault/src/features/microservice_chat/data/datasources/chat_sessions_datasource.dart';
import 'package:lazervault/src/features/microservice_chat/cubit/chat_sessions_cubit.dart';
import 'package:lazervault/src/generated/direct_chat.pbgrpc.dart'
    as direct_chat_grpc;
import 'package:lazervault/core/services/chat_session_manager.dart';
// End Microservice Chat Imports

import 'package:flutter_dotenv/flutter_dotenv.dart';

// Gift Cards Imports
import 'package:lazervault/src/features/gift_cards/data/datasources/gift_card_remote_data_source.dart';
import 'package:lazervault/src/features/gift_cards/data/datasources/gift_card_remote_data_source_grpc.dart';
import 'package:lazervault/src/features/gift_cards/data/repositories/gift_card_repository_impl.dart';
import 'package:lazervault/src/features/gift_cards/domain/repositories/i_gift_card_repository.dart';
import 'package:lazervault/src/features/gift_cards/cubit/gift_card_cubit.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/gift_cards_screen.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/my_gift_cards_screen.dart';
// End Gift Cards Imports

// Identity Verification Imports
import 'package:lazervault/src/features/identity/data/repositories/identity_repository_impl.dart';
import 'package:lazervault/src/features/identity/domain/repositories/i_identity_repository.dart';

import 'package:lazervault/src/features/support/data/repositories/support_repository_impl.dart';
import 'package:lazervault/src/features/support/domain/repositories/i_support_repository.dart';
import 'package:lazervault/src/generated/support.pbgrpc.dart' as support_grpc;
import 'package:lazervault/src/features/identity/cubit/identity_cubit.dart';
// End Identity Verification Imports

// Stocks Imports
import 'package:lazervault/src/features/stocks/data/datasources/stock_remote_data_source.dart';
import 'package:lazervault/src/features/stocks/data/datasources/stock_remote_data_source_impl.dart';
import 'package:lazervault/src/features/stocks/data/datasources/stock_remote_data_source_grpc_impl.dart';
import 'package:lazervault/src/features/stocks/data/repositories/stock_repository_impl.dart';
import 'package:lazervault/src/features/stocks/domain/repositories/i_stock_repository.dart';
import 'package:lazervault/src/features/stocks/domain/usecases/get_stocks_usecase.dart';
import 'package:lazervault/src/features/stocks/domain/usecases/get_portfolio_usecase.dart';
import 'package:lazervault/src/features/stocks/domain/usecases/place_order_usecase.dart';
import 'package:lazervault/src/features/stocks/domain/usecases/get_watchlists_usecase.dart';
import 'package:lazervault/src/features/stocks/cubit/stock_cubit.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_details_screen.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_trade_payment_screen.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_trade_review_screen.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_trade_receipt_screen.dart';
import 'package:lazervault/src/features/stocks/domain/entities/stock_entity.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_chart_details_screen.dart';
import 'package:lazervault/core/grpc/grpc_channel_manager.dart';
// End Stocks Imports

// Crypto Imports
import 'package:lazervault/src/core/grpc/crypto_grpc_client.dart';
import 'package:lazervault/src/features/crypto/data/datasources/crypto_remote_data_source.dart';
import 'package:lazervault/src/features/crypto/data/repositories/crypto_repository_impl.dart';
import 'package:lazervault/src/features/crypto/domain/repositories/crypto_repository.dart';
import 'package:lazervault/src/features/crypto/domain/entities/crypto_entity.dart';
import 'package:lazervault/src/features/crypto/cubit/crypto_cubit.dart';
import 'package:lazervault/src/features/rmb/data/rmb_grpc_client.dart';
import 'package:lazervault/src/features/rmb/cubit/rmb_cubit.dart';
import 'package:lazervault/src/features/crypto/cubit/crypto_config_cubit.dart';
import 'package:lazervault/src/features/crypto/cubit/crypto_withdraw_cubit.dart';
import 'package:lazervault/src/features/crypto/presentation/view/crypto_screen.dart'
    as CryptoFeature;
import 'package:lazervault/src/features/crypto/presentation/view/crypto_chart_details_screen.dart';
import 'package:lazervault/src/features/crypto/presentation/view/crypto_detail_screen.dart';
// End Crypto Imports

// Crowdfund Imports
import 'package:lazervault/src/generated/crowdfund.pbgrpc.dart'
    as crowdfund_grpc;
import 'package:lazervault/src/features/crowdfund/data/datasources/crowdfund_grpc_data_source.dart';
import 'package:lazervault/src/generated/uplift.pbgrpc.dart' as uplift_grpc;
import 'package:lazervault/src/features/uplift/data/uplift_repository.dart';
import 'package:lazervault/src/features/uplift/presentation/cubit/uplift_cubit.dart';
import 'package:lazervault/src/features/crowdfund/data/repositories/crowdfund_repository_impl.dart';
import 'package:lazervault/src/features/crowdfund/data/services/crowdfund_donor_rating_service.dart';
import 'package:lazervault/src/features/crowdfund/data/services/crowdfund_pdf_service.dart';
import 'package:lazervault/src/features/crowdfund/data/services/crowdfund_report_service.dart';
import 'package:lazervault/src/features/crowdfund/data/services/crowdfund_share_service.dart';
import 'package:lazervault/src/features/group_account/services/group_account_report_service.dart';
import 'package:lazervault/src/features/crowdfund/domain/repositories/crowdfund_repository.dart';
import 'package:lazervault/src/features/crowdfund/domain/usecases/crowdfund_usecases.dart';
import 'package:lazervault/src/features/crowdfund/presentation/cubit/crowdfund_cubit.dart';
import 'package:lazervault/src/features/crowdfund/presentation/cubit/leaderboard_cubit.dart';
// End Crowdfund Imports

// Invoice Imports
import 'package:lazervault/src/features/invoice/data/repositories/invoice_repository_grpc_impl.dart';
import 'package:lazervault/src/features/invoice/domain/repositories/invoice_repository.dart';
import 'package:lazervault/src/features/invoice/presentation/cubit/invoice_cubit.dart';
import 'package:lazervault/src/features/invoice/presentation/notifiers/invoice_refresh_notifier.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_list_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/view/create_invoice_carousel.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_details_screen.dart';
import 'package:lazervault/src/features/pay_invoice/presentation/view/pay_invoice_screen.dart';
import 'package:lazervault/src/features/pay_invoice/presentation/cubit/pay_invoice_cubit.dart';
import 'package:lazervault/src/features/pay_invoice/data/repositories/pay_invoice_repository_grpc_impl.dart';
import 'package:lazervault/src/features/pay_invoice/data/datasources/pay_invoice_local_datasource.dart';
import 'package:lazervault/src/features/pay_invoice/domain/repositories/pay_invoice_repository.dart';

// Tagged Invoice Imports
import 'package:lazervault/src/features/invoice/domain/repositories/tagged_invoice_repository.dart';
import 'package:lazervault/src/features/invoice/data/repositories/tagged_invoice_repository_grpc_impl.dart';
import 'package:lazervault/src/features/invoice/presentation/cubit/tagged_invoice_cubit.dart';
// End Tagged Invoice Imports

// Portfolio Imports
import 'package:lazervault/src/features/portfolio/domain/repositories/portfolio_repository.dart';
import 'package:lazervault/src/features/portfolio/data/repositories/portfolio_repository_grpc_impl.dart';
import 'package:lazervault/src/features/portfolio/presentation/cubit/portfolio_cubit.dart';
// End Portfolio Imports

// End Invoice Imports

// Tag Pay Imports
import 'package:lazervault/src/features/tag_pay/data/repositories/tag_pay_repository_grpc_impl.dart';
import 'package:lazervault/src/features/tag_pay/domain/repositories/tag_pay_repository.dart';
import 'package:lazervault/src/features/tag_pay/presentation/cubit/tag_pay_cubit.dart';
import 'package:lazervault/src/features/escrow/data/repositories/escrow_repository_grpc_impl.dart';
import 'package:lazervault/src/features/escrow/domain/repositories/escrow_repository.dart';
import 'package:lazervault/src/features/escrow/presentation/cubit/escrow_cubit.dart';
// End Tag Pay Imports

// Split Bills Imports
import 'package:lazervault/src/features/split_bills/data/repositories/split_bill_repository_grpc_impl.dart';
import 'package:lazervault/src/features/split_bills/domain/repositories/split_bill_repository.dart';
import 'package:lazervault/src/features/split_bills/presentation/cubit/split_bill_cubit.dart';
import 'package:lazervault/src/features/split_bills/presentation/cubit/split_bill_count_cubit.dart';
import 'package:lazervault/src/features/pending_actions/presentation/cubit/pending_actions_cubit.dart';
// End Split Bills Imports

// QR Payment Imports
import 'package:lazervault/src/features/qr_payment/data/datasources/qr_payment_remote_datasource.dart';
import 'package:lazervault/src/features/qr_payment/data/repositories/qr_payment_repository_impl.dart';
import 'package:lazervault/src/features/qr_payment/domain/repositories/qr_payment_repository.dart';
import 'package:lazervault/src/features/qr_payment/services/qr_pay_websocket_service.dart';
import 'package:lazervault/src/features/id_pay/services/id_pay_websocket_service.dart';
import 'package:lazervault/src/features/qr_payment/presentation/cubit/qr_payment_cubit.dart';
// End QR Payment Imports

// IDPay Imports
import 'package:lazervault/src/features/id_pay/data/datasources/id_pay_remote_datasource.dart';
import 'package:lazervault/src/features/id_pay/data/repositories/id_pay_repository_impl.dart';
import 'package:lazervault/src/features/id_pay/domain/repositories/id_pay_repository.dart';
import 'package:lazervault/src/features/id_pay/presentation/cubit/id_pay_cubit.dart';
// End IDPay Imports

// Contactless Payment (NFC) Imports
import 'package:lazervault/src/features/contactless_payment/data/repositories/contactless_payment_repository_impl.dart';
import 'package:lazervault/src/features/contactless_payment/domain/repositories/contactless_payment_repository.dart';
import 'package:lazervault/src/features/contactless_payment/services/contactless_websocket_service.dart';
import 'package:lazervault/src/features/contactless_payment/presentation/cubit/contactless_payment_cubit.dart';
// End Contactless Payment Imports

// Electricity Bill Imports
import 'package:lazervault/src/features/electricity_bill/data/datasources/electricity_bill_remote_datasource.dart';
import 'package:lazervault/src/features/electricity_bill/data/repositories/electricity_bill_repository_impl.dart';
import 'package:lazervault/src/features/electricity_bill/domain/repositories/electricity_bill_repository.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/cubit/electricity_bill_cubit.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/cubit/beneficiary_cubit.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/cubit/auto_recharge_cubit.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/cubit/reminder_cubit.dart';
// End Electricity Bill Imports

// Cable TV Imports
import 'package:lazervault/src/features/cable_tv/data/datasources/cable_tv_remote_datasource.dart';
import 'package:lazervault/src/features/cable_tv/data/datasources/cable_tv_beneficiary_remote_datasource.dart';
import 'package:lazervault/src/features/cable_tv/data/repositories/cable_tv_repository_impl.dart';
import 'package:lazervault/src/features/cable_tv/domain/repositories/cable_tv_repository.dart';
import 'package:lazervault/src/features/cable_tv/presentation/cubit/cable_tv_cubit.dart';
import 'package:lazervault/src/features/cable_tv/presentation/cubit/cable_tv_beneficiary_cubit.dart';
import 'package:lazervault/src/features/cable_tv/presentation/cubit/cable_tv_auto_recharge_cubit.dart';
import 'package:lazervault/src/features/cable_tv/presentation/cubit/cable_tv_reminder_cubit.dart';
import 'package:lazervault/src/features/water_bill/data/datasources/water_beneficiary_remote_datasource.dart';
import 'package:lazervault/src/features/water_bill/presentation/cubit/water_beneficiary_cubit.dart';
import 'package:lazervault/src/features/water_bill/presentation/cubit/water_auto_recharge_cubit.dart';
import 'package:lazervault/src/features/water_bill/presentation/cubit/water_reminder_cubit.dart';
// End Cable TV Imports

// Education Imports
import 'package:lazervault/src/features/education/data/datasources/education_remote_datasource.dart';
import 'package:lazervault/src/features/education/data/datasources/education_beneficiary_remote_datasource.dart';
import 'package:lazervault/src/features/education/data/repositories/education_repository_impl.dart';
import 'package:lazervault/src/features/education/domain/repositories/education_repository.dart';
import 'package:lazervault/src/features/education/presentation/cubit/education_cubit.dart';
import 'package:lazervault/src/features/education/presentation/cubit/education_beneficiary_cubit.dart';
import 'package:lazervault/src/features/education/presentation/cubit/education_reminder_cubit.dart';
// End Education Imports

// Water Bill Imports
import 'package:lazervault/src/features/water_bill/data/datasources/water_bill_remote_datasource.dart';
import 'package:lazervault/src/features/water_bill/data/repositories/water_bill_repository_impl.dart';
import 'package:lazervault/src/features/water_bill/domain/repositories/water_bill_repository.dart';
import 'package:lazervault/src/features/water_bill/presentation/cubit/water_bill_cubit.dart';
// End Water Bill Imports

// Internet Bill Imports
import 'package:lazervault/src/features/internet_bill/data/datasources/internet_bill_remote_datasource.dart';
import 'package:lazervault/src/features/internet_bill/data/repositories/internet_bill_repository_impl.dart';
import 'package:lazervault/src/features/internet_bill/domain/repositories/internet_bill_repository.dart';
import 'package:lazervault/src/features/internet_bill/presentation/cubit/internet_bill_cubit.dart';
import 'package:lazervault/src/features/internet_bill/data/datasources/internet_beneficiary_remote_datasource.dart';
import 'package:lazervault/src/features/internet_bill/presentation/cubit/internet_beneficiary_cubit.dart';
import 'package:lazervault/src/features/internet_bill/presentation/cubit/internet_auto_recharge_cubit.dart';
import 'package:lazervault/src/features/internet_bill/presentation/cubit/internet_reminder_cubit.dart';
// End Internet Bill Imports

// Data Bundles Imports
import 'package:lazervault/src/features/data_bundles/data/datasources/data_bundles_remote_datasource.dart';
import 'package:lazervault/src/features/data_bundles/data/datasources/data_beneficiary_remote_datasource.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/data_beneficiary_cubit.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/data_auto_recharge_cubit.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/data_reminder_cubit.dart';
import 'package:lazervault/src/features/data_bundles/data/repositories/data_bundles_repository_impl.dart';
import 'package:lazervault/src/features/data_bundles/domain/repositories/data_bundles_repository.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/auto_renew_cubit.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/data_bundles_cubit.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/intl_data_cubit.dart';
import 'package:lazervault/src/features/data_bundles/data/datasources/intl_data_remote_datasource.dart';
// End Data Bundles Imports

// Subscription Tracker Imports
import 'package:lazervault/src/features/subscriptions/data/datasources/subscription_remote_datasource.dart';
import 'package:lazervault/src/features/subscriptions/data/repositories/subscription_repository_impl.dart';
import 'package:lazervault/src/features/subscriptions/domain/repositories/i_subscription_repository.dart';
import 'package:lazervault/src/features/subscriptions/domain/usecases/get_active_subscriptions_usecase.dart';
import 'package:lazervault/src/features/subscriptions/domain/usecases/get_subscription_summary_usecase.dart';
import 'package:lazervault/src/features/subscriptions/domain/usecases/get_subscription_spending_usecase.dart';
import 'package:lazervault/src/features/subscriptions/presentation/cubit/subscription_tracker_cubit.dart';
// End Subscription Tracker Imports

// ePIN (Recharge card printing) Imports
import 'package:lazervault/src/features/epin/data/datasources/epin_remote_datasource.dart';
import 'package:lazervault/src/features/epin/data/repositories/epin_repository_impl.dart';
import 'package:lazervault/src/features/epin/domain/repositories/epin_repository.dart';
import 'package:lazervault/src/features/epin/presentation/cubit/epin_cubit.dart';
// Betting (Fund betting account) Imports
import 'package:lazervault/src/features/betting/data/datasources/betting_remote_datasource.dart';
import 'package:lazervault/src/features/betting/data/repositories/betting_repository_impl.dart';
import 'package:lazervault/src/features/betting/domain/repositories/betting_repository.dart';
import 'package:lazervault/src/features/betting/presentation/cubit/betting_cubit.dart';
// Bulk SMS Imports
import 'package:lazervault/src/features/bulk_sms/data/datasources/bulk_sms_remote_datasource.dart';
import 'package:lazervault/src/features/bulk_sms/data/repositories/bulk_sms_repository_impl.dart';
import 'package:lazervault/src/features/bulk_sms/domain/repositories/bulk_sms_repository.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/cubit/bulk_sms_cubit.dart';
// Airtime Imports
import 'package:lazervault/src/features/airtime/data/datasources/airtime_local_datasource.dart';
import 'package:lazervault/src/features/airtime/data/datasources/airtime_beneficiary_remote_datasource.dart';
import 'package:lazervault/src/features/airtime/data/datasources/airtime_remote_datasource.dart';
import 'package:lazervault/src/features/airtime/data/repositories/airtime_repository_impl.dart';
import 'package:lazervault/src/features/airtime/domain/repositories/airtime_repository.dart';
import 'package:lazervault/src/features/airtime/presentation/cubit/airtime_cubit.dart';
import 'package:lazervault/src/features/airtime/presentation/cubit/airtime_reminder_cubit.dart';
import 'package:lazervault/src/features/airtime/data/datasources/intl_airtime_remote_datasource.dart';
import 'package:lazervault/src/features/airtime/presentation/cubit/intl_airtime_cubit.dart';
import 'package:lazervault/src/features/airtime_to_cash/data/datasources/airtime_to_cash_remote_datasource.dart';
import 'package:lazervault/src/features/airtime_to_cash/data/repositories/airtime_to_cash_repository_impl.dart';
import 'package:lazervault/src/features/airtime_to_cash/domain/repositories/airtime_to_cash_repository.dart';
import 'package:lazervault/src/features/airtime_to_cash/presentation/cubit/airtime_to_cash_cubit.dart';
// End Airtime Imports

import 'package:lazervault/src/features/investments/presentation/view/investments_screen.dart';
import 'package:lazervault/src/features/investments/data/datasources/multi_asset_data_source.dart';
import 'package:lazervault/src/features/investments/presentation/cubit/multi_asset_cubit.dart';

// AI Scan to Pay Imports
import 'package:lazervault/src/features/ai_scan_to_pay/data/datasources/ai_scan_remote_datasource.dart';
import 'package:lazervault/src/features/ai_scan_to_pay/data/repositories/ai_scan_repository_impl.dart';
import 'package:lazervault/src/features/ai_scan_to_pay/domain/repositories/ai_scan_repository.dart';
import 'package:lazervault/src/features/ai_scan_to_pay/domain/usecases/ai_scan_usecases.dart';
import 'package:lazervault/src/features/ai_scan_to_pay/presentation/cubit/ai_scan_cubit.dart';

// Group Account Imports
import 'package:lazervault/src/features/group_account/data/datasources/group_account_remote_data_source.dart';
import 'package:lazervault/src/features/group_account/data/datasources/group_account_grpc_data_source.dart';
import 'package:lazervault/src/features/group_account/data/repositories/group_account_repository_impl.dart';
import 'package:lazervault/src/features/group_account/data/services/payout_assignment_service.dart';
import 'package:lazervault/src/features/group_account/domain/repositories/group_account_repository.dart';
import 'package:lazervault/src/features/group_account/domain/usecases/group_account_usecases.dart';
import 'package:lazervault/src/features/group_account/presentation/cubit/group_account_cubit.dart';
import 'package:lazervault/src/features/group_account/presentation/cubit/discovery_cubit.dart';
import 'package:lazervault/src/features/group_account/presentation/views/group_account_list_screen.dart';

// Family Account Imports
import 'package:lazervault/src/features/family_account/data/datasources/family_account_remote_data_source.dart';
import 'package:lazervault/src/features/family_account/data/datasources/family_account_grpc_data_source.dart';
import 'package:lazervault/src/features/family_account/data/datasources/family_slots_data_source.dart';
import 'package:lazervault/src/features/family_account/data/repositories/family_account_repository_impl.dart';
import 'package:lazervault/src/features/family_account/domain/repositories/family_account_repository.dart';
import 'package:lazervault/src/features/family_account/domain/usecases/family_account_usecases.dart';
import 'package:lazervault/src/features/family_account/presentation/cubit/family_account_cubit.dart';
import 'package:lazervault/src/generated/family_accounts.pbgrpc.dart'
    as family_accounts_grpc;
import 'package:dio/dio.dart';

// Move Money Imports
import 'package:lazervault/src/features/move_money/data/datasources/move_money_grpc_datasource.dart';
import 'package:lazervault/src/features/move_money/cubit/move_money_cubit.dart';
import 'package:lazervault/src/features/move_money/cubit/mandate_cubit.dart';
import 'package:lazervault/src/features/move_money/cubit/wallet_transfer_cubit.dart';

// Plan My Day Imports
import 'package:lazervault/src/features/plan_my_day/data/repositories/plan_my_day_repository_impl.dart';
import 'package:lazervault/src/features/plan_my_day/domain/repositories/i_plan_my_day_repository.dart';
import 'package:lazervault/src/features/plan_my_day/presentation/cubit/plan_my_day_cubit.dart';
import 'package:lazervault/src/features/plan_my_day/services/calendar_sync_service.dart';
import 'package:lazervault/src/features/plan_my_day/email/data/email_websocket_service.dart';
import 'package:lazervault/src/features/plan_my_day/email/data/repositories/email_repository.dart';
import 'package:lazervault/src/features/plan_my_day/email/presentation/cubit/email_cubit.dart';
import 'package:lazervault/src/features/plan_my_day/contacts/data/contact_repository.dart';
import 'package:lazervault/src/features/plan_my_day/contacts/presentation/cubit/contact_cubit.dart';
import 'package:lazervault/src/features/plan_my_day/notes/data/note_repository.dart';
import 'package:lazervault/src/features/plan_my_day/notes/presentation/note_cubit.dart';
import 'package:lazervault/src/features/plan_my_day/habits/data/habit_repository.dart';
import 'package:lazervault/src/features/plan_my_day/habits/presentation/habit_cubit.dart';

import 'package:lazervault/src/features/sprayme/data/datasources/sprayme_remote_datasource.dart';
import 'package:lazervault/src/features/sprayme/data/repositories/sprayme_repository_impl.dart';
import 'package:lazervault/src/features/sprayme/domain/repositories/i_sprayme_repository.dart';
import 'package:lazervault/src/features/sprayme/presentation/cubit/sprayme_cubit.dart';
import 'package:lazervault/src/features/sprayme/presentation/cubit/spray_room_cubit.dart';
import 'package:lazervault/src/features/sprayme/presentation/cubit/spray_live_cubit.dart';
import 'package:lazervault/src/features/sprayme/services/sprayme_websocket_service.dart';
import 'package:lazervault/src/features/sprayme/services/sprayme_chat_service.dart';
import 'package:lazervault/src/features/sprayme/services/spray_lazerai_service.dart';

// Insurance Imports
import 'package:lazervault/src/features/insurance/data/datasources/insurance_remote_datasource.dart';
import 'package:lazervault/src/features/insurance/data/repositories/insurance_repository_impl.dart';
import 'package:lazervault/src/features/insurance/domain/repositories/insurance_repository.dart';
import 'package:lazervault/src/features/insurance/presentation/cubit/insurance_cubit.dart';
import 'package:lazervault/src/features/insurance/presentation/cubit/create_policy_cubit.dart';
import 'package:lazervault/src/features/insurance/presentation/cubit/my_claims_cubit.dart';
import 'package:lazervault/src/features/insurance/presentation/cubit/purchase_history_cubit.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_list_screen.dart';

// Lock Funds Feature
import 'package:lazervault/src/features/lock_funds/domain/repositories/lock_funds_repository.dart';
import 'package:lazervault/src/features/lock_funds/data/repositories/lock_funds_repository_impl.dart';
import 'package:lazervault/src/features/lock_funds/presentation/cubit/lock_funds_cubit.dart';
import 'package:lazervault/src/features/lock_funds/presentation/cubit/create_lock_cubit.dart';

// Contact Sync Imports
import 'package:lazervault/core/services/contact_service.dart';
import 'package:lazervault/src/features/contacts/data/repositories/contact_sync_repository.dart';
import 'package:lazervault/src/features/contacts/domain/usecases/sync_contacts_usecase.dart';
import 'package:lazervault/src/features/contacts/domain/usecases/get_synced_contacts_usecase.dart';
import 'package:lazervault/src/features/contacts/domain/usecases/find_lazervault_users_usecase.dart';
import 'package:lazervault/src/features/contacts/domain/usecases/convert_contact_to_recipient_usecase.dart';
import 'package:lazervault/src/features/contacts/presentation/cubit/contact_sync_cubit.dart';
// End Contact Sync Imports

// Statistics Imports
import 'package:lazervault/src/core/network/grpc_client.dart';
import 'package:lazervault/src/features/statistics/data/financial_analytics_repository.dart';
import 'package:lazervault/src/features/statistics/cubit/statistics_cubit.dart';
import 'package:lazervault/src/features/statistics/cubit/category_management_cubit.dart';
// Budget Imports
import 'package:lazervault/src/features/statistics/data/budget_repository.dart';
import 'package:lazervault/src/features/statistics/data/budget_ai_service.dart';
import 'package:lazervault/src/features/statistics/cubit/budget_cubit.dart';
// End Statistics Imports

// Portfolio Imports - Using GrpcClient
// (Portfolio imports moved to top of file with other imports)
// End Portfolio Imports

// Auto-Save Imports
import 'package:lazervault/src/generated/autosave.pbgrpc.dart';
import 'package:lazervault/src/features/autosave/data/repositories/autosave_repository_impl.dart';
import 'package:lazervault/src/features/autosave/domain/repositories/i_autosave_repository.dart';
import 'package:lazervault/src/features/autosave/domain/usecases/create_autosave_rule_usecase.dart';
import 'package:lazervault/src/features/autosave/domain/usecases/get_autosave_rules_usecase.dart';
import 'package:lazervault/src/features/autosave/domain/usecases/update_autosave_rule_usecase.dart';
import 'package:lazervault/src/features/autosave/domain/usecases/toggle_autosave_rule_usecase.dart';
import 'package:lazervault/src/features/autosave/domain/usecases/delete_autosave_rule_usecase.dart';
import 'package:lazervault/src/features/autosave/domain/usecases/get_autosave_transactions_usecase.dart';
import 'package:lazervault/src/features/autosave/domain/usecases/get_autosave_statistics_usecase.dart';
import 'package:lazervault/src/features/autosave/domain/usecases/trigger_autosave_usecase.dart';
import 'package:lazervault/src/features/autosave/presentation/cubit/autosave_cubit.dart';
// Cards Imports
import 'package:lazervault/src/features/cards/data/datasources/card_remote_data_source.dart';
import 'package:lazervault/src/features/cards/data/repositories/card_repository_impl.dart';
import 'package:lazervault/src/features/cards/domain/repositories/i_card_repository.dart';
import 'package:lazervault/src/features/cards/domain/usecases/create_virtual_card_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/create_disposable_card_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/get_user_cards_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/get_card_details_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/freeze_card_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/unfreeze_card_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/cancel_card_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/update_card_nickname_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/update_card_spending_limit_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/set_default_card_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/request_physical_card_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/set_card_pin_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/reveal_card_pin_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/reveal_card_details_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/fund_card_usecase.dart';
import 'package:lazervault/src/features/cards/domain/usecases/withdraw_from_card_usecase.dart';
import 'package:lazervault/src/features/cards/presentation/cubit/card_cubit.dart';
// End Cards Imports

// Transaction History Imports
import 'package:lazervault/src/core/grpc/accounts_grpc_client.dart';
import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/src/features/transaction_history/data/datasources/transaction_history_cache_datasource.dart';
import 'package:lazervault/src/features/transaction_history/data/repository/transaction_history_repository_grpc.dart';
import 'package:lazervault/src/features/transaction_history/domain/repository/transaction_history_repository.dart';
import 'package:lazervault/src/features/transaction_history/presentation/cubit/transaction_history_cubit.dart';
import 'package:lazervault/src/features/recipients/presentation/cubit/recipient_transaction_history_cubit.dart';
import 'package:lazervault/src/features/transaction_history/presentation/screens/dashboard_transaction_history_screen.dart';
import 'package:lazervault/src/features/transaction_history/presentation/screens/service_transaction_history_screen.dart';
// End Transaction History Imports

// Payroll Imports (Business)
import 'package:lazervault/src/generated/payroll.pbgrpc.dart' as payroll_pb;
import 'package:lazervault/src/features/payroll/data/repositories/payroll_repository_grpc_impl.dart';
import 'package:lazervault/src/features/payroll/domain/repositories/payroll_repository.dart';
import 'package:lazervault/src/features/payroll/presentation/cubit/payroll_cubit.dart';
// End Payroll Imports

// Inventory Imports (Business)
import 'package:lazervault/src/features/inventory/data/repositories/inventory_repository_grpc_impl.dart';
import 'package:lazervault/src/features/inventory/domain/repositories/inventory_repository.dart';
import 'package:lazervault/src/features/inventory/presentation/cubit/inventory_cubit.dart';
// End Inventory Imports

// Customer CRM Imports (Business)
import 'package:lazervault/src/features/customers/data/repositories/customer_repository_grpc_impl.dart';
import 'package:lazervault/src/features/customers/domain/repositories/customer_repository.dart';
import 'package:lazervault/src/features/customers/presentation/cubit/customer_cubit.dart';
import 'package:lazervault/src/features/expenses/data/repositories/expense_repository_grpc_impl.dart';
import 'package:lazervault/src/features/expenses/domain/repositories/expense_repository.dart';
import 'package:lazervault/src/features/expenses/presentation/cubit/expense_cubit.dart';
// End Customer Imports

// Tax Management Imports (Business)
import 'package:lazervault/src/features/tax/data/repositories/tax_repository_grpc_impl.dart';
import 'package:lazervault/src/features/tax/domain/repositories/tax_repository.dart';
import 'package:lazervault/src/features/tax/presentation/cubit/tax_cubit.dart';
// End Tax Imports

// Inventory Enhanced Imports (Business)
import 'package:lazervault/src/features/inventory/data/repositories/inventory_enhanced_repository_grpc_impl.dart';
import 'package:lazervault/src/features/inventory/domain/repositories/inventory_enhanced_repository.dart';
import 'package:lazervault/src/features/inventory/presentation/cubit/inventory_enhanced_cubit.dart';
// End Inventory Enhanced Imports

// Business Dashboard Imports
// End Business Dashboard Imports

// Business Analytics Imports
import 'package:lazervault/src/features/business_analytics/presentation/cubit/business_analytics_cubit.dart';
import 'package:lazervault/src/features/recipients/data/datasources/lazervault_account_lookup.dart';
import 'package:lazervault/src/features/recipients/data/repositories/unified_user_search_repository.dart';
import 'package:lazervault/src/features/recipients/presentation/cubit/unified_user_search_cubit.dart';
// End Business Analytics Imports

final serviceLocator = GetIt.instance;

Future<void> init() async {
  // Note: Environment variables are loaded in main.dart before calling init()
  // This allows selecting the correct .env file (.env vs .env.prod) based on device type

  // ================== External / gRPC / HTTP ==================
  serviceLocator.registerLazySingleton(http.Client.new);

  // Register Voice Biometrics Service
  serviceLocator.registerLazySingleton<VoiceBiometricsService>(
    () => VoiceBiometricsService(
      baseUrl: dotenv.env['VOICE_AGENT_GATEWAY_URL'] ??
          endpointRegistry.httpVoiceAgent,
      client: serviceLocator<http.Client>(),
    ),
  );

  // Register App Update Service + Cubit (store version check). The service is a
  // pure local check (cached FeatureFlags + PackageInfo); the cubit drives the
  // dashboard update banner/modal/forced-gate. Mirrors the lazySingleton-service
  // + factory-cubit pattern used across the app.
  serviceLocator.registerLazySingleton<AppUpdateService>(
    () => AppUpdateService(),
  );
  serviceLocator.registerFactory<AppUpdateCubit>(
    () => AppUpdateCubit(serviceLocator<AppUpdateService>()),
  );

  // Register App Patch Service (OTA code-push OTA observer). Read-only; no-ops on
  // non-OTA code-push builds. Used to nudge a restart once a Dart patch downloads.
  serviceLocator.registerLazySingleton<AppPatchService>(
    () => AppPatchService(),
  );

  // Register Transaction PIN Service
  serviceLocator.registerLazySingleton<ITransactionPinService>(
    () => TransactionPinService(
      client: serviceLocator<TransactionPinServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      accountManager: serviceLocator<AccountManager>(),
    ),
  );

  // Register Transaction PIN Cubit
  serviceLocator.registerFactory<TransactionPinCubit>(
    () => TransactionPinCubit(serviceLocator<ITransactionPinService>()),
  );

  // Register PIN Management Cubit
  serviceLocator.registerFactory<PinManagementCubit>(
    () => PinManagementCubit(serviceLocator<ITransactionPinService>()),
  );

  // Register FlutterSecureStorage
  serviceLocator.registerLazySingleton<FlutterSecureStorage>(
    () => const FlutterSecureStorage(
      aOptions: AndroidOptions(
        encryptedSharedPreferences: true,
        resetOnError: true,
      ),
    ),
  );

  // Register Logger
  serviceLocator.registerLazySingleton<Logger>(
    () => Logger(
      printer: PrettyPrinter(
        methodCount: 2,
        errorMethodCount: 8,
        lineLength: 120,
        colors: true,
        printEmojis: true,
        dateTimeFormat: DateTimeFormat.onlyTimeAndSinceStart,
      ),
    ),
  );

  // Register SecureStorageService
  serviceLocator.registerLazySingleton<SecureStorageService>(
    () => SecureStorageService(serviceLocator<FlutterSecureStorage>()),
  );

  // Adaptive quick-services usage tally (local + backend sync).
  serviceLocator.registerLazySingleton<ServiceOrderService>(
    () => ServiceOrderService(serviceLocator<SecureStorageService>()),
  );
  serviceLocator.registerLazySingleton<ServiceUsageService>(
    () => ServiceUsageService(serviceLocator<SecureStorageService>()),
  );

  // Register DeviceInfoPlugin for device identification
  serviceLocator.registerLazySingleton<DeviceInfoPlugin>(
    () => DeviceInfoPlugin(),
  );

  // Register DeviceService for device tracking (signup flow)
  serviceLocator.registerLazySingleton<DeviceService>(
    () => DeviceService(
      serviceLocator<FlutterSecureStorage>(),
      serviceLocator<DeviceInfoPlugin>(),
    ),
  );

  // Register SignupStateService for signup draft persistence
  serviceLocator.registerLazySingleton<SignupStateService>(
    () => SignupStateService(serviceLocator<FlutterSecureStorage>()),
  );

  // Register LocaleManager for centralized locale/country state management
  serviceLocator.registerLazySingleton<LocaleManager>(
    () => LocaleManager(),
  );

  // Panic Balance — decoy balance camouflage (display-only; never touches real
  // balances). Singleton so balance widgets, triggers, settings and the AI-synced
  // config all share one source of truth. Initialized at startup in main().
  serviceLocator.registerLazySingleton<PanicBalanceService>(
    () => PanicBalanceService(),
  );

  // Register CurrencySyncService for currency synchronization between local and server
  serviceLocator.registerLazySingleton<CurrencySyncService>(
    () => CurrencySyncService(
      profileRepository: serviceLocator<IProfileRepository>(),
      localeManager: serviceLocator<LocaleManager>(),
      logger: serviceLocator<Logger>(),
    ),
  );

  // Register AccountManager for centralized active account state management
  // Note: Active account is NOT persisted - it's kept in memory only to prevent stale data
  serviceLocator.registerLazySingleton<AccountManager>(
    () => AccountManager(),
  );

  // Register DashboardStateManager for preserving carousel positions across navigation
  serviceLocator.registerLazySingleton<DashboardStateManager>(
    () => DashboardStateManager(),
  );

  // Register PushNotificationsService — wires Firebase + FCM + foreground display.
  // Initialised in main.dart; auth flow calls registerCurrentToken() post-login.
  serviceLocator.registerLazySingleton<PushNotificationsService>(
    () => PushNotificationsService(
      secureStorage: serviceLocator<SecureStorageService>(),
      accountManager: serviceLocator<AccountManager>(),
      localeManager: serviceLocator<LocaleManager>(),
    ),
  );

  // Register gRPC Call Options Helper with LocaleManager and AccountManager
  // Token refresh callback will be set up after AuthRepository is created
  serviceLocator.registerLazySingleton<GrpcCallOptionsHelper>(
    () => GrpcCallOptionsHelper(
      serviceLocator<FlutterSecureStorage>(),
      localeManager: serviceLocator<LocaleManager>(),
      accountManager: serviceLocator<AccountManager>(),
      // onTokenRefreshNeeded will be set later
    ),
  );

  // ===== MULTI-GATEWAY ARCHITECTURE =====
  // Register independent gateway channels for optimal API organization:
  // 1. Core Gateway (50070) - Auth, Accounts, Users, Support, Referrals, Notifications
  // 2. Commerce Gateway (50071) - Utility Payments, GiftCards, Statistics
  // 3. Investment Gateway (50072) - Stocks, Crypto, Portfolio, Analytics
  // 4. Transfer Gateway (50076) - Payments, Transfers
  // 5. Banking Gateway (50077) - Banking, Virtual Accounts, Bank Verification
  // 6. Products Gateway (50078) - Group Accounts, AutoSave, Crowdfund

  // Core Gateway Channel - For authentication and core account operations
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createCoreChannel(),
    instanceName: 'coreChannel',
  );

  // Commerce Gateway Channel - For utility payments, invoices, statistics
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createCommerceChannel(),
    instanceName: 'commerceChannel',
  );

  // Financial Gateway Channel - For gift cards, lock funds (PiggyVault), exchange
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createFinancialChannel(),
    instanceName: 'financialChannel',
  );

  // RMB cross-border payout — routes through Financial Gateway (gRPC 50071),
  // which proxies to rmb-service. Client is a singleton; the cubit is a factory
  // so each landing screen gets a fresh instance.
  serviceLocator.registerLazySingleton<RmbGrpcClient>(
    () => RmbGrpcClient(
      channel: serviceLocator<ClientChannel>(instanceName: 'financialChannel'),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );
  serviceLocator.registerFactory<RmbCubit>(
    () => RmbCubit(serviceLocator<RmbGrpcClient>()),
  );

  // Exchange Service Channel - routes through Financial Gateway (gRPC 50071).
  // financial-gateway/main.go owns `pb.RegisterExchangeServiceServer`;
  // exchange-service itself sits at 50081 and is reached transitively
  // via the gateway. Override through EXCHANGE_GRPC_PORT /
  // EXCHANGE_GRPC_HOST in the project-root .env.
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createExchangeChannel(),
    instanceName: 'exchangeChannel',
  );

  // Investment Gateway Channel - For stocks, crypto, portfolio, analytics
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createInvestmentChannel(),
    instanceName: 'investmentChannel',
  );

  // Transfer Gateway Channel - For payments, transfers
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createTransferChannel(),
    instanceName: 'transferChannel',
  );

  // Banking Gateway Channel - For banking operations via gateway (port 50077)
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createBankingGatewayChannel(),
    instanceName: 'bankingChannel',
  );

  // Products Gateway Channel - For autosave, crowdfund, insurance
  // Note: Group Accounts are routed through Commerce Gateway
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createProductsChannel(),
    instanceName: 'productsChannel',
  );

  // Contactless Payment Gateway Channel - For NFC contactless payments
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createContactlessChannel(),
    instanceName: 'contactlessChannel',
  );

  // Default channel for backward compatibility (points to Core Gateway)
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => serviceLocator<ClientChannel>(instanceName: 'coreChannel'),
  );

  // Register gRPC Clients
  serviceLocator.registerLazySingleton<user_grpc.UserServiceClient>(
    () => user_grpc.UserServiceClient(serviceLocator<ClientChannel>()),
  );
  serviceLocator.registerLazySingleton<auth_proto.AuthServiceClient>(
    () => auth_proto.AuthServiceClient(serviceLocator<ClientChannel>()),
  );
  serviceLocator.registerLazySingleton<TransactionPinServiceClient>(
    () => TransactionPinServiceClient(serviceLocator<ClientChannel>()),
  );
  serviceLocator.registerLazySingleton<DepositServiceClient>(
    () => DepositServiceClient(
        serviceLocator<ClientChannel>(instanceName: 'bankingChannel')),
  );
  serviceLocator.registerLazySingleton<account_grpc.AccountServiceClient>(
    () => account_grpc.AccountServiceClient(serviceLocator<ClientChannel>()),
  );
  serviceLocator.registerLazySingleton<accounts_grpc.AccountsServiceClient>(
    () => accounts_grpc.AccountsServiceClient(serviceLocator<ClientChannel>()),
  );
  serviceLocator
      .registerLazySingleton<family_accounts_grpc.FamilyAccountsServiceClient>(
    () => family_accounts_grpc.FamilyAccountsServiceClient(
        serviceLocator<ClientChannel>()),
  );
  serviceLocator.registerLazySingleton<RecipientServiceClient>(
    () => RecipientServiceClient(
        serviceLocator<ClientChannel>(instanceName: 'coreChannel')),
  );
  serviceLocator.registerLazySingleton<WithdrawServiceClient>(
    () => WithdrawServiceClient(
        serviceLocator<ClientChannel>(instanceName: 'bankingChannel')),
  );
  // Banking Service Client - For production-grade transfers via banking-service
  serviceLocator.registerLazySingleton<banking_grpc.BankingServiceClient>(
    () => banking_grpc.BankingServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'bankingChannel'),
    ),
  );

  // Card acceptance (SoftPOS). The merchant's phone as the terminal — the
  // reader SDK is vendor-supplied, but the charge/status/history calls run
  // through here.
  serviceLocator.registerLazySingleton<CardAcceptanceDataSource>(
    () => CardAcceptanceDataSource(
      client: serviceLocator<banking_grpc.BankingServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );
  serviceLocator.registerLazySingleton<AIChatServiceClient>(
    () => AIChatServiceClient(serviceLocator<ClientChannel>()),
  );
  serviceLocator.registerLazySingleton<FacialRecognitionServiceClient>(
    () => FacialRecognitionServiceClient(serviceLocator<ClientChannel>()),
  );
  serviceLocator.registerLazySingleton<support_grpc.SupportServiceClient>(
    () => support_grpc.SupportServiceClient(serviceLocator<ClientChannel>()),
  );
  serviceLocator.registerLazySingleton<ContactSyncServiceClient>(
    () => ContactSyncServiceClient(serviceLocator<ClientChannel>()),
  );
  // Group Account Service - Uses Financial Gateway (50071) which routes to group-accounts-service (50066)
  serviceLocator.registerLazySingleton<GroupAccountServiceClient>(
    () => GroupAccountServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'financialChannel'),
    ),
  );
  serviceLocator.registerLazySingleton<AutoSaveServiceClient>(
    () => AutoSaveServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'productsChannel'),
    ),
  );
  serviceLocator.registerLazySingleton<crowdfund_grpc.CrowdfundServiceClient>(
    () => crowdfund_grpc.CrowdfundServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'productsChannel'),
    ),
  );
  // Uplift ("fund a business" — reverse-crowdfund) shares the products gateway.
  serviceLocator.registerLazySingleton<uplift_grpc.UpliftServiceClient>(
    () => uplift_grpc.UpliftServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'productsChannel'),
    ),
  );
  // Vendor Campaigns (launch-day promotions at partner venues) shares the
  // products gateway too.
  serviceLocator.registerLazySingleton<vendor_grpc.VendorCampaignServiceClient>(
    () => vendor_grpc.VendorCampaignServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'productsChannel'),
    ),
  );
  serviceLocator.registerLazySingleton<VendorCampaignRepository>(
    () => VendorCampaignRepository(
      client: serviceLocator<vendor_grpc.VendorCampaignServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );
  // FACTORY, not a singleton: the screen owns its cubit and closes it on pop,
  // and a singleton would be handed back already closed on the second visit.
  serviceLocator.registerFactory<VendorCampaignCubit>(
    () => VendorCampaignCubit(serviceLocator<VendorCampaignRepository>()),
  );
  // Event ticketing shares the products gateway as well.
  serviceLocator.registerLazySingleton<ticketing_grpc.TicketingServiceClient>(
    () => ticketing_grpc.TicketingServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'productsChannel'),
    ),
  );
  serviceLocator.registerLazySingleton<TicketingRepository>(
    () => TicketingRepository(
      client: serviceLocator<ticketing_grpc.TicketingServiceClient>(),
      callOptions: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );
  // FACTORY, for the same reason the vendor cubit above is one: the screen owns
  // it and closes it on pop, so a singleton would be handed back already closed
  // on the second visit.
  serviceLocator.registerFactory<TicketingCubit>(
    () => TicketingCubit(serviceLocator<TicketingRepository>()),
  );
  serviceLocator.registerLazySingleton<UpliftRepository>(
    () => UpliftRepository(
      client: serviceLocator<uplift_grpc.UpliftServiceClient>(),
      callOptions: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );
  serviceLocator.registerFactory<UpliftCubit>(
    () => UpliftCubit(serviceLocator<UpliftRepository>()),
  );
  // Portfolio temporarily disabled
  // serviceLocator.registerLazySingleton<PortfolioServiceClient>(
  //   () => PortfolioServiceClient(serviceLocator<ClientChannel>()),
  // );
  serviceLocator.registerLazySingleton<ReferralServiceClient>(
    () => ReferralServiceClient(serviceLocator<ClientChannel>()),
  );

  // Voice Biometrics Service Channel - Direct connection to voice-biometrics-service (port 50060)
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createVoiceBiometricsChannel(),
    instanceName: 'voiceBiometricsChannel',
  );
  // Voice Biometrics Service Client
  serviceLocator.registerLazySingleton<VoiceBiometricsServiceClient>(
    () => VoiceBiometricsServiceClient(
        serviceLocator<ClientChannel>(instanceName: 'voiceBiometricsChannel')),
  );

  // Notifications Service Client - Uses Core Gateway (50070)
  // TODO: Uncomment when notifications.pbgrpc.dart is generated
  // serviceLocator.registerLazySingleton<NotificationsServiceClient>(
  //   () => NotificationsServiceClient(
  //     serviceLocator<ClientChannel>(instanceName: 'coreChannel'),
  //   ),
  // );

  // Payments Service Client (for account verification, transfers, etc.)
  // Uses Transfer Gateway (50076) for payments-related operations
  serviceLocator.registerLazySingleton<payments_grpc.PaymentsServiceClient>(
    () => payments_grpc.PaymentsServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'transferChannel'),
    ),
  );
  // Behavioural fraud detection (per-user toggle + freeze status + self-unfreeze).
  serviceLocator.registerLazySingleton<FraudDetectionService>(
    () => FraudDetectionService(
      serviceLocator<payments_grpc.PaymentsServiceClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Statistics Service Client - Uses Investment Gateway (9090)
  serviceLocator.registerLazySingleton<statistics_grpc.StatisticsServiceClient>(
    () => statistics_grpc.StatisticsServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'investmentChannel'),
    ),
  );

  // ================== Feature: Authentication ==================

  // Data Sources
  serviceLocator.registerLazySingleton<AuthenticationRemoteDataSource>(
      () => AuthenticationRemoteDataSourceImpl(serviceLocator<http.Client>()));

  // Repositories
  serviceLocator.registerLazySingleton<IAuthRepository>(() {
    final authRepo = AuthRepositoryImpl(
      userServiceClient: serviceLocator<user_grpc.UserServiceClient>(),
      authServiceClient: serviceLocator<auth_proto.AuthServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      deviceService: serviceLocator<DeviceService>(),
    );

    // Wire up automatic token rotation callback
    // This allows all gRPC calls to automatically refresh tokens when they expire
    serviceLocator<GrpcCallOptionsHelper>().onTokenRefreshNeeded = () async {
      print('🔄 Token rotation triggered by expired token');
      return await authRepo.refreshTokensSimple();
    };

    print('✅ Token rotation callback wired up successfully');
    return authRepo;
  });

  serviceLocator.registerLazySingleton<IFaceRecognitionRepository>(
      () => FaceRecognitionRepositoryImpl(
            facialRecognitionServiceClient:
                serviceLocator<FacialRecognitionServiceClient>(),
            callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
          ));

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => SignUpUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => LoginUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => LoginWithPasscodeUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => RegisterPasscodeUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => ChangePasscodeUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => SignInWithGoogleUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => SignInWithAppleUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => ForgotPasswordUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => VerifyEmailUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => ResendVerificationUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => ResetPasswordUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => CheckEmailAvailabilityUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => RegisterFaceUseCase(serviceLocator<IFaceRecognitionRepository>()));
  serviceLocator.registerLazySingleton(
      () => VerifyFaceUseCase(serviceLocator<IFaceRecognitionRepository>()));
  serviceLocator.registerLazySingleton(
      () => RequestPhoneVerificationUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => VerifyPhoneNumberUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => VerifyIdentityUseCase(serviceLocator<IAuthRepository>()));
  serviceLocator.registerLazySingleton(
      () => ValidateTokenUseCase(serviceLocator<IAuthRepository>()));

  // Blocs/Cubits
  // LAZY SINGLETON, not a factory.
  //
  // AuthenticationCubit holds the signed-in identity in memory
  // (`_currentProfile`). As a factory, every serviceLocator call handed back a
  // NEW cubit with a null profile, and the login screens each created their
  // own. So a sign-in set the identity on the login screen's instance while
  // the dashboard read the root instance, which never learned about it: tokens
  // were in storage so the tiles and API calls worked, but the drawer rendered
  // "Guest User" and anything gated on the profile waited on an identity that
  // was sitting in a different object. It showed up most on the new-device OTP
  // path because that screen creates one more instance again.
  //
  // Every provider for this cubit MUST therefore use BlocProvider.value:
  // BlocProvider(create:) closes the bloc when its widget unmounts, which on a
  // shared instance would close the app-wide session cubit the moment a login
  // screen popped.
  serviceLocator.registerLazySingleton(() => AuthenticationCubit(
        login: serviceLocator<LoginUseCase>(),
        loginWithPasscode: serviceLocator<LoginWithPasscodeUseCase>(),
        registerPasscode: serviceLocator<RegisterPasscodeUseCase>(),
        signUp: serviceLocator<SignUpUseCase>(),
        signInWithGoogle: serviceLocator<SignInWithGoogleUseCase>(),
        signInWithApple: serviceLocator<SignInWithAppleUseCase>(),
        forgotPassword: serviceLocator<ForgotPasswordUseCase>(),
        resetPassword: serviceLocator<ResetPasswordUseCase>(),
        verifyEmail: serviceLocator<VerifyEmailUseCase>(),
        resendVerification: serviceLocator<ResendVerificationUseCase>(),
        checkEmailAvailability: serviceLocator<CheckEmailAvailabilityUseCase>(),
        verifyIdentity: serviceLocator<VerifyIdentityUseCase>(),
        validateToken: serviceLocator<ValidateTokenUseCase>(),
        createVirtualAccount: serviceLocator<CreateVirtualAccountUseCase>(),
        authRepository: serviceLocator<IAuthRepository>(),
        storage: serviceLocator<FlutterSecureStorage>(),
        currencySyncService: serviceLocator<CurrencySyncService>(),
        accountManager: serviceLocator<AccountManager>(),
        signupStateService: serviceLocator<SignupStateService>(),
        validateReferralCode: serviceLocator<ValidateReferralCodeUseCase>(),
      ));

  // Dedicated cubit for the "Phone Number + Passcode" auth flow (signup +
  // login). Factory so each entry into the flow gets a clean instance.
  serviceLocator.registerFactory(() => PhonePasscodeCubit(
        authRepository: serviceLocator<IAuthRepository>(),
        storage: serviceLocator<FlutterSecureStorage>(),
        signupStateService: serviceLocator<SignupStateService>(),
      ));

  // Dedicated cubit for the phone+passcode "Forgot your passcode?" reset flow.
  serviceLocator.registerFactory(() => PasscodeResetCubit(
        authRepository: serviceLocator<IAuthRepository>(),
      ));

  serviceLocator.registerFactory(() => FaceVerificationCubit(
        registerFace: serviceLocator<RegisterFaceUseCase>(),
        verifyFace: serviceLocator<VerifyFaceUseCase>(),
      ));

  serviceLocator.registerFactory(() => EmailVerificationCubit(
        verifyEmailUseCase: serviceLocator<VerifyEmailUseCase>(),
        resendVerificationUseCase: serviceLocator<ResendVerificationUseCase>(),
      ));

  serviceLocator.registerFactory(() => PhoneVerificationCubit(
        requestPhoneVerificationUseCase:
            serviceLocator<RequestPhoneVerificationUseCase>(),
        verifyPhoneNumberUseCase: serviceLocator<VerifyPhoneNumberUseCase>(),
      ));

  // ================== Feature: Profile ==================

  // Services — profile-picture upload pipeline
  // (Flutter → core-gateway proxy → storage-service signed-PUT).
  serviceLocator.registerLazySingleton<ProfilePictureUploadService>(
    () => ProfilePictureUploadService(
      endpoints: EndpointRegistry.instance,
      storage: serviceLocator<FlutterSecureStorage>(),
    ),
  );

  // Services — bank-scan upload pipeline (same shape as profile-picture
  // but lands under users/<uid>/bank-scans/* so a future audit query
  // can scope to scans without touching profile photos). Used by the
  // OCR flow in select-recipients → bank_scan_datasource.
  serviceLocator.registerLazySingleton<BankScanUploadService>(
    () => BankScanUploadService(
      endpoints: EndpointRegistry.instance,
      storage: serviceLocator<FlutterSecureStorage>(),
    ),
  );

  // Repositories
  serviceLocator
      .registerLazySingleton<IProfileRepository>(() => ProfileRepositoryImpl(
            userServiceClient: serviceLocator<user_grpc.UserServiceClient>(),
            authServiceClient: serviceLocator<auth_proto.AuthServiceClient>(),
            callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
            profilePictureUploadService:
                serviceLocator<ProfilePictureUploadService>(),
            // A GETTER, not an instance. LazervaultAccountLookup takes an
            // IProfileRepository of its own, so resolving it here would be a
            // construction cycle and get_it would recurse on the first
            // lookup. Deferring to call time means both exist by then.
            accountLookup: () => serviceLocator<LazervaultAccountLookup>(),
          ));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => ProfileCubit(
        repository: serviceLocator<IProfileRepository>(),
        currencySyncService: serviceLocator<CurrencySyncService>(),
      ));

  // ================== Feature: Identity Verification ==================

  // Repositories
  serviceLocator
      .registerLazySingleton<IIdentityRepository>(() => IdentityRepositoryImpl(
            userServiceClient: serviceLocator<user_grpc.UserServiceClient>(),
            authServiceClient: serviceLocator<auth_proto.AuthServiceClient>(),
            callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
          ));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => IdentityCubit(
        repository: serviceLocator<IIdentityRepository>(),
      ));

  // ================== Feature: KYC ==================

  // gRPC Data Source (All KYC RPCs on AuthServiceClient)
  serviceLocator.registerLazySingleton<KYCGrpcDataSource>(
    () => KYCGrpcDataSource(
      authClient: serviceLocator<auth_proto.AuthServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Repositories (Now using gRPC instead of HTTP)
  serviceLocator.registerLazySingleton<KYCRepository>(() => KYCRepositoryImpl(
        grpcDataSource: serviceLocator<KYCGrpcDataSource>(),
      ));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => KYCCubit(
        repository: serviceLocator<KYCRepository>(),
      ));

  // ================== Feature: Social Linking ==================

  // Data Sources
  serviceLocator.registerLazySingleton<SocialLinkingGrpcDataSource>(
    () => SocialLinkingGrpcDataSource(
      serviceLocator<auth_proto.AuthServiceClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => SocialLinkingCubit(
        serviceLocator<SocialLinkingGrpcDataSource>(),
      ));

  // ================== Feature: Support & Help ==================

  // Repositories
  serviceLocator
      .registerLazySingleton<ISupportRepository>(() => SupportRepositoryImpl(
            supportServiceClient:
                serviceLocator<support_grpc.SupportServiceClient>(),
            callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
          ));

  // ================== Feature: Statements ==================

  // Repositories
  serviceLocator.registerLazySingleton<IStatementRepository>(() =>
      StatementRepositoryImpl(
        accountsClient: serviceLocator<accounts_grpc.AccountsServiceClient>(),
        secureStorage: serviceLocator<SecureStorageService>(),
      ));

  // File service (download + open + print of the rendered statement)
  serviceLocator.registerLazySingleton<StatementFileService>(
      () => StatementFileService());

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => DownloadStatementUseCase(serviceLocator<IStatementRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetStatementHistoryUseCase(serviceLocator<IStatementRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => StatementCubit(
        downloadStatementUseCase: serviceLocator<DownloadStatementUseCase>(),
        getStatementHistoryUseCase:
            serviceLocator<GetStatementHistoryUseCase>(),
      ));

  // ================== Feature: Currency Exchange ==================

  // Register Exchange Service Client — routes through Financial Gateway
  // (50071) which proxies to exchange-service (50081) via gRPC.
  serviceLocator.registerLazySingleton<ExchangeServiceClient>(
    () => ExchangeServiceClient(
        serviceLocator<ClientChannel>(instanceName: 'exchangeChannel')),
  );

  // Exchange Feature Config
  serviceLocator.registerLazySingleton<ExchangeFeatureConfig>(
    () => const ExchangeFeatureConfig(),
  );

  // Repositories
  serviceLocator.registerLazySingleton<IExchangeRepository>(
    () => ExchangeRepositoryImpl(
      exchangeClient: serviceLocator<ExchangeServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Raw HTTP service for the Report Issue flow. Uses financial-gateway's
  // explicit /v1/exchange/report-issue route (reverse-proxied to
  // exchange-service's HTTP port) — not on the gRPC surface since it's a
  // simple user-text CRUD.
  serviceLocator.registerLazySingleton<ReportIssueService>(
    () => ReportIssueService(
      dio: serviceLocator<Dio>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Recipient-field requirements for the corridor's ACTIVE rail. Same
  // raw-HTTP route pattern as ReportIssueService. The fields differ per
  // provider — Nomba's Canadian payouts want a transit number Flutterwave
  // never asks for — so the form asks the backend rather than carrying a
  // bundled copy that silently drifts.
  serviceLocator.registerLazySingleton<TransferRequirementsService>(
    () => TransferRequirementsService(
      dio: serviceLocator<Dio>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // The bank list for the recipient form's picker, from the rail that will carry the
  // corridor. Separate from BankRepository because a bank CODE is a routing identifier
  // belonging to that rail: BankRepository's bundled directory covers GB/GH/KE/NG/US/ZA,
  // so Fincra's TZS, UGX, XOF and XAF corridors had an EMPTY picker — a dead end at the
  // last step of an otherwise working form.
  serviceLocator.registerLazySingleton<PayoutBankDirectoryService>(
    () => PayoutBankDirectoryService(
      dio: serviceLocator<Dio>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Authed HTTP client for pausing/resuming bill-payment reminders. Posts to
  // commerce-gateway's /bills/reminders/{pause,resume} routes; base URL and
  // bearer token resolve exactly like ReportIssueService (endpoint registry +
  // GrpcCallOptionsHelper.withAuth). Shared by every reminder list screen.
  serviceLocator.registerLazySingleton<ReminderStatusService>(
    () => ReminderStatusService(
      dio: serviceLocator<Dio>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Exchange WebSocket service — single shared socket for terminal-state
  // push from financial-gateway. Replaces the old polling loop in the
  // processing screen. Registered as singleton so all cubits share one
  // connection.
  // Live transfer status. One shared socket, lazily connected by whatever
  // needs it (today: the in-chat receipt card, which otherwise can only poll).
  // It was written long ago and never registered, so nothing could reach it —
  // and the gateway it talks to was itself dropping every event, so there was
  // nothing to reach. Both ends are fixed now.
  serviceLocator.registerLazySingleton<TransferWebSocketService>(
    () => TransferWebSocketService(
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );

  serviceLocator.registerLazySingleton<ExchangeWebSocketService>(
    () => ExchangeWebSocketService(),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => ExchangeCubit(
        repository: serviceLocator<IExchangeRepository>(),
        wsService: serviceLocator<ExchangeWebSocketService>(),
      ));

  serviceLocator.registerFactory(() => DashboardRatesCubit(
        repository: serviceLocator<IExchangeRepository>(),
      ));

  // Exchange-recipient trust / prediction (informational, READ-ONLY).
  // Mirrors the transfer prediction shape: the data source returns null on
  // any failure (UNIMPLEMENTED, timeout, parse error) so the cubit lands on
  // ExchangePredictionUnavailable and the host widget renders a neutral
  // card — never blocking the transfer. See
  // currency_exchange/data/datasources/exchange_prediction_remote_data_source.dart
  // for the pending backend contract.
  serviceLocator.registerLazySingleton<IExchangePredictionRemoteDataSource>(
    () => ExchangePredictionRemoteDataSourceImpl(
      client: serviceLocator<ExchangeServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  serviceLocator.registerFactory(() => ExchangePredictionCubit(
        dataSource: serviceLocator<IExchangePredictionRemoteDataSource>(),
      ));

  // ================== Feature: Multi-Country ==================

  // gRPC Client - routes through core-gateway (default channel)
  serviceLocator.registerLazySingleton<
      multi_country_grpc.MultiCountryAccountServiceClient>(
    () => multi_country_grpc.MultiCountryAccountServiceClient(
        serviceLocator<ClientChannel>()),
  );

  // Repository
  serviceLocator.registerLazySingleton<IMultiCountryRepository>(
    () => MultiCountryRepositoryImpl(
      serviceLocator<multi_country_grpc.MultiCountryAccountServiceClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Cubit
  serviceLocator.registerFactory<MultiCountryCubit>(
    () => MultiCountryCubit(serviceLocator<IMultiCountryRepository>()),
  );

  // ================== Feature: Referral ==================

  // Repositories
  serviceLocator
      .registerLazySingleton<IReferralRepository>(() => ReferralRepositoryImpl(
            referralServiceClient: serviceLocator<ReferralServiceClient>(),
            callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
          ));

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => ValidateReferralCodeUseCase(serviceLocator<IReferralRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetMyReferralCodeUseCase(serviceLocator<IReferralRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetMyReferralStatsUseCase(serviceLocator<IReferralRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetMyReferralsUseCase(serviceLocator<IReferralRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetReferralLeaderboardUseCase(serviceLocator<IReferralRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetMyPointsBalanceUseCase(serviceLocator<IReferralRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetMyPointsHistoryUseCase(serviceLocator<IReferralRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetPointsConfigUseCase(serviceLocator<IReferralRepository>()));
  // The country's actual referral reward. Registered because the "How it
  // works" card used compiled-in GBP defaults without it — the use case and
  // the RPC both already existed and were simply never wired to the cubit.
  serviceLocator.registerLazySingleton(() =>
      GetCountryRewardConfigUseCase(serviceLocator<IReferralRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => ReferralCubit(
        validateReferralCode: serviceLocator<ValidateReferralCodeUseCase>(),
        getMyReferralCode: serviceLocator<GetMyReferralCodeUseCase>(),
        getMyReferralStats: serviceLocator<GetMyReferralStatsUseCase>(),
        getMyReferrals: serviceLocator<GetMyReferralsUseCase>(),
        getLeaderboard: serviceLocator<GetReferralLeaderboardUseCase>(),
        getMyPointsBalance: serviceLocator<GetMyPointsBalanceUseCase>(),
        getMyPointsHistory: serviceLocator<GetMyPointsHistoryUseCase>(),
        getPointsConfig: serviceLocator<GetPointsConfigUseCase>(),
        getCountryRewardConfig: serviceLocator<GetCountryRewardConfigUseCase>(),
      ));

  // ================== Feature: WhatsApp Banking ==================

  // gRPC Client
  serviceLocator.registerLazySingleton<WhatsAppServiceClient>(
    () => WhatsAppServiceClient(serviceLocator<ClientChannel>()),
  );

  // Repositories
  serviceLocator
      .registerLazySingleton<IWhatsAppRepository>(() => WhatsAppRepositoryImpl(
            serviceClient: serviceLocator<WhatsAppServiceClient>(),
            callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
          ));

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => GetLinkStatusUseCase(serviceLocator<IWhatsAppRepository>()));
  serviceLocator.registerLazySingleton(
      () => InitiateLinkingUseCase(serviceLocator<IWhatsAppRepository>()));
  serviceLocator.registerLazySingleton(
      () => VerifyLinkingUseCase(serviceLocator<IWhatsAppRepository>()));
  serviceLocator.registerLazySingleton(
      () => UnlinkAccountUseCase(serviceLocator<IWhatsAppRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetSecuritySettingsUseCase(serviceLocator<IWhatsAppRepository>()));
  serviceLocator.registerLazySingleton(() =>
      whatsapp_usecases.UpdateSecuritySettingsUseCase(
          serviceLocator<IWhatsAppRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => WhatsAppBankingCubit(
        getLinkStatus: serviceLocator<GetLinkStatusUseCase>(),
        initiateLinking: serviceLocator<InitiateLinkingUseCase>(),
        verifyLinking: serviceLocator<VerifyLinkingUseCase>(),
        unlinkAccount: serviceLocator<UnlinkAccountUseCase>(),
        getSecuritySettings: serviceLocator<GetSecuritySettingsUseCase>(),
        updateSecuritySettings:
            serviceLocator<whatsapp_usecases.UpdateSecuritySettingsUseCase>(),
      ));

  // ================== Feature: Channel Management ==================

  // Repository (reuses TransactionPinServiceClient from Transaction PIN feature)
  serviceLocator
      .registerLazySingleton<IChannelRepository>(() => ChannelRepositoryImpl(
            pinClient: serviceLocator<TransactionPinServiceClient>(),
            callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
            secureStorage: serviceLocator<SecureStorageService>(),
          ));

  // Cubit
  serviceLocator.registerFactory(() => ChannelManagementCubit(
        repository: serviceLocator<IChannelRepository>(),
      ));

  // ================== Feature: Account Cards Summary ==================

  // Repositories
  serviceLocator.registerLazySingleton<IAccountSummaryRepository>(
      () => AccountSummaryRepositoryImpl(
            serviceLocator<accounts_grpc.AccountsServiceClient>(),
            serviceLocator<family_accounts_grpc.FamilyAccountsServiceClient>(),
            serviceLocator<GrpcCallOptionsHelper>(),
          ));

  // Use Cases
  serviceLocator.registerLazySingleton(() =>
      GetAccountSummariesUseCase(serviceLocator<IAccountSummaryRepository>()));

  // Blocs/Cubits
  // WebSocket Balance Update Service (register before cubit that depends on it)
  serviceLocator.registerLazySingleton(() => BalanceWebSocketService(
        secureStorage: serviceLocator<SecureStorageService>(),
        accountManager: serviceLocator<AccountManager>(),
      ));

  serviceLocator
      .registerFactory<AccountCardsSummaryCubit>(() => AccountCardsSummaryCubit(
            serviceLocator<GetAccountSummariesUseCase>(),
            accountManager: serviceLocator<AccountManager>(),
            localeManager: serviceLocator<LocaleManager>(),
            wsService: serviceLocator<BalanceWebSocketService>(),
          ));
  serviceLocator.registerLazySingleton(
      () => BalanceWebSocketCubit(serviceLocator<BalanceWebSocketService>()));
  serviceLocator.registerLazySingleton(() => BankingWebSocketService(
        secureStorage: serviceLocator<SecureStorageService>(),
        accountManager: serviceLocator<AccountManager>(),
      ));

  // ================== Feature: Card Settings ==================

  // Repositories
  serviceLocator.registerLazySingleton<ICardSettingsRepository>(
      () => CardSettingsRepositoryImpl(
            serviceLocator<account_grpc.AccountServiceClient>(),
            serviceLocator<GrpcCallOptionsHelper>(),
          ));

  // Use Cases
  serviceLocator.registerLazySingleton(() =>
      GetAccountDetailsUseCase(serviceLocator<ICardSettingsRepository>()));
  serviceLocator.registerLazySingleton(() =>
      UpdateSecuritySettingsUseCase(serviceLocator<ICardSettingsRepository>()));
  serviceLocator.registerLazySingleton(() =>
      UpdateAccountStatusUseCase(serviceLocator<ICardSettingsRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => CardSettingsCubit(
        serviceLocator<GetAccountDetailsUseCase>(),
        serviceLocator<UpdateSecuritySettingsUseCase>(),
        serviceLocator<UpdateAccountStatusUseCase>(),
      ));

  // ================== Feature: Account Actions ==================
  // Registered below near line ~2766 (requires account_grpc, accounts_grpc, SecureStorageService)

  // ================== Feature: Recipients ==================

  // Repositories
  serviceLocator.registerLazySingleton<IRecipientRepository>(
    () => RecipientRepositoryImpl(
      serviceLocator<RecipientServiceClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => GetRecipientsUseCase(serviceLocator<IRecipientRepository>()));
  serviceLocator.registerLazySingleton(
      () => AddRecipientUseCase(serviceLocator<IRecipientRepository>()));
  serviceLocator.registerLazySingleton(
      () => ToggleFavoriteUseCase(serviceLocator<IRecipientRepository>()));
  serviceLocator.registerLazySingleton(
      () => UpdateAliasUseCase(serviceLocator<IRecipientRepository>()));
  serviceLocator.registerLazySingleton(
      () => DeleteRecipientUseCase(serviceLocator<IRecipientRepository>()));

  // Resolves a typed ACCOUNT NUMBER to the Lazervault account it names, so a
  // payee can be found by the identifier they are most likely to have handed
  // out — and so a bank-destination flow can see that a number is INTERNAL
  // before it pays an external rail for it. Shared by the unified search and
  // the account-verification cubit; see LazervaultAccountLookup.
  serviceLocator.registerLazySingleton(() => LazervaultAccountLookup(
        accountsClient: serviceLocator<accounts_grpc.AccountsServiceClient>(),
        callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
        secureStorage: serviceLocator<SecureStorageService>(),
        profileRepository: serviceLocator<IProfileRepository>(),
      ));

  // Unified user search (local saved recipients incl. alias → global users).
  serviceLocator.registerLazySingleton(() => UnifiedUserSearchRepository(
        serviceLocator<SecureStorageService>(),
        client: serviceLocator<http.Client>(),
        accountLookup: serviceLocator<LazervaultAccountLookup>(),
      ));
  serviceLocator.registerFactory(() =>
      UnifiedUserSearchCubit(serviceLocator<UnifiedUserSearchRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => RecipientCubit(
        getRecipientsUseCase: serviceLocator<GetRecipientsUseCase>(),
        addRecipientUseCase: serviceLocator<AddRecipientUseCase>(),
        toggleFavoriteUseCase: serviceLocator<ToggleFavoriteUseCase>(),
        updateAliasUseCase: serviceLocator<UpdateAliasUseCase>(),
        deleteRecipientUseCase: serviceLocator<DeleteRecipientUseCase>(),
        cacheManager: serviceLocator<SWRCacheManager>(),
      ));

  // ================== Feature: Funds (Deposit) ==================

  // Repositories
  serviceLocator
      .registerLazySingleton<IDepositRepository>(() => DepositRepositoryImpl(
            serviceLocator<DepositServiceClient>(),
            serviceLocator<GrpcCallOptionsHelper>(),
          ));

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => InitiateDepositUseCase(serviceLocator<IDepositRepository>()));

  // Blocs/Cubits
  // Lazy singleton (not factory) so the deposit screen + its modal sheets all
  // resolve the SAME instance via serviceLocator — the modal CTAs run from a
  // context above the screen's BlocProvider, so context.read would miss it.
  serviceLocator.registerLazySingleton(() => DepositCubit(
        serviceLocator<InitiateDepositUseCase>(),
        bankingWebSocketService: serviceLocator<BankingWebSocketService>(),
      ));

  // Holds the in-flight deposit context across a KYC detour so a no-KYC user
  // who must verify mid-deposit returns and resumes the deposit. Singleton so
  // it survives the deposit-screen -> KYC -> deposit-screen route churn.
  serviceLocator.registerLazySingleton(() => PendingDeposit());

  // ================== Feature: Open Banking (Mono) ==================

  // Data Sources - REST (legacy, kept for fallback)
  serviceLocator.registerLazySingleton<OpenBankingRemoteDataSource>(
    () => OpenBankingRemoteDataSource(
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );

  // ================== Feature: read-only "view as user" ==================
  //
  // Admin-only. The role is enforced server-side at both endpoints and again
  // at the mint; the client-side check only decides whether to show the entry
  // point.
  serviceLocator.registerLazySingleton<ImpersonationService>(
    () => ImpersonationService(serviceLocator<SecureStorageService>()),
  );
  // Singleton: the banner sits above the navigator and must survive every
  // route change, so one instance for the life of the app.
  serviceLocator.registerLazySingleton<ImpersonationSession>(
    () => ImpersonationSession(serviceLocator<SecureStorageService>()),
  );

  // Data Sources - gRPC (preferred for deposits). Registered BEFORE
  // BankRepository because the repository now takes it as its primary
  // transport.
  serviceLocator.registerLazySingleton<OpenBankingGrpcDataSource>(
    () => OpenBankingGrpcDataSource(
      serviceLocator<banking_grpc.BankingServiceClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // The ACTIVE payout rail's bank list — NOT Flutterwave's. The rail is
  // whatever `GetBanks` reports (`provider` on the response), cached for 24h
  // keyed by that rail name, with the bundled list only as a last resort.
  //
  // gRPC is passed in because REST `/api/v1/banks` 404s at the public edge
  // (no ingress rule for the path) while gRPC GetBanks answers correctly
  // through the same hostname — see BankRepository.grpc for the measurement.
  serviceLocator.registerLazySingleton<BankRepository>(
    () => BankRepository(
      serviceLocator<OpenBankingRemoteDataSource>(),
      serviceLocator<SecureStorageService>(),
      grpc: serviceLocator<OpenBankingGrpcDataSource>(),
    ),
  );

  // Blocs/Cubits - Using gRPC for better performance
  // Lazy singleton: shared state (linked accounts, credit score) persists across tab switches
  serviceLocator.registerLazySingleton(() =>
      OpenBankingCubit.withGrpc(serviceLocator<OpenBankingGrpcDataSource>()));

  // Credit Score AI Insights Service
  serviceLocator.registerLazySingleton<CreditScoreAIService>(
    () => CreditScoreAIService(
      dio: serviceLocator<Dio>(),
      baseUrl: dotenv.env['CHAT_GATEWAY_URL'] ?? endpointRegistry.httpChatAgent,
      getAccessToken: () async {
        final token =
            await serviceLocator<SecureStorageService>().getAccessToken();
        return token ?? '';
      },
    ),
  );

  // ================== Feature: Funds (Withdrawal) ==================

  // Repositories
  serviceLocator.registerLazySingleton<IWithdrawalRepository>(
      () => WithdrawalRepositoryImpl(
            serviceLocator<WithdrawServiceClient>(),
            serviceLocator<GrpcCallOptionsHelper>(),
          ));

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => InitiateWithdrawalUseCase(serviceLocator<IWithdrawalRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(
      () => WithdrawalCubit(serviceLocator<InitiateWithdrawalUseCase>()));

  // ================== Feature: Funds (Transfer) ==================

  // Data Sources - Payments Service (via Transfer Gateway 50076)
  serviceLocator.registerLazySingleton<IPaymentsTransferDataSource>(
    () => PaymentsTransferDataSourceImpl(
      serviceLocator<payments_grpc.PaymentsServiceClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => TransferCubit(
        paymentsTransferDataSource:
            serviceLocator<IPaymentsTransferDataSource>(),
        mutationQueue: serviceLocator<MutationQueue>(),
      ));

  // Informational, READ-ONLY transfer success prediction (non-blocking).
  serviceLocator.registerFactory(() => TransferPredictionCubit(
        paymentsTransferDataSource:
            serviceLocator<IPaymentsTransferDataSource>(),
      ));

  // ================== Feature: Funds (Batch Transfer) ==================

  // Data Sources
  serviceLocator.registerLazySingleton<IBatchTransferRemoteDataSource>(
    () => BatchTransferRemoteDataSourceImpl(
      serviceLocator<payments_grpc.PaymentsServiceClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<IBatchTransferRepository>(
    () => BatchTransferRepositoryImpl(
        remoteDataSource: serviceLocator<IBatchTransferRemoteDataSource>()),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(() =>
      InitiateBatchTransferUseCase(serviceLocator<IBatchTransferRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetBatchTransfersUseCase(serviceLocator<IBatchTransferRepository>()));
  serviceLocator.registerLazySingleton(() => GetBatchTransferDetailUseCase(
      serviceLocator<IBatchTransferRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => BatchTransferCubit(
        initiateBatchTransferUseCase:
            serviceLocator<InitiateBatchTransferUseCase>(),
        getBatchTransfersUseCase: serviceLocator<GetBatchTransfersUseCase>(),
        getBatchTransferDetailUseCase:
            serviceLocator<GetBatchTransferDetailUseCase>(),
      ));

  // ================== Feature: Saved Batches (drafts) + Batch Receipts ==================

  // gRPC client (saved-batches RPCs live on the same PaymentsService —
  // see proto. Registered separately because the existing generated
  // PaymentsServiceClient does not yet include these methods.)
  serviceLocator.registerLazySingleton<saved_batches_grpc.SavedBatchesClient>(
    () => saved_batches_grpc.SavedBatchesClient(
      serviceLocator<ClientChannel>(instanceName: 'transferChannel'),
    ),
  );

  // Data source
  serviceLocator.registerLazySingleton<ISavedBatchRemoteDataSource>(
    () => SavedBatchRemoteDataSourceImpl(
      serviceLocator<saved_batches_grpc.SavedBatchesClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Repository
  serviceLocator.registerLazySingleton<ISavedBatchRepository>(
    () => SavedBatchRepositoryImpl(
        remoteDataSource: serviceLocator<ISavedBatchRemoteDataSource>()),
  );

  // Cubits (factories — each screen instance gets its own)
  serviceLocator.registerFactory(
    () =>
        SavedBatchesCubit(repository: serviceLocator<ISavedBatchRepository>()),
  );
  serviceLocator.registerFactory(
    () => SavedBatchDetailCubit(
        repository: serviceLocator<ISavedBatchRepository>()),
  );
  serviceLocator.registerFactory(
    () =>
        BatchReceiptCubit(repository: serviceLocator<ISavedBatchRepository>()),
  );

  // ================== Feature: Recurring Transfers ==================

  // Data Sources
  serviceLocator.registerLazySingleton<IRecurringTransferDataSource>(
    () => RecurringTransferDataSourceImpl(
      serviceLocator<payments_grpc.PaymentsServiceClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<IRecurringTransferRepository>(
    () => RecurringTransferRepositoryImpl(
        serviceLocator<IRecurringTransferDataSource>()),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => RecurringTransferCubit(
        repository: serviceLocator<IRecurringTransferRepository>(),
      ));

  // ================== Feature: AI Chat ==================

  // Multi-tab chat sessions HTTP client — used by the ChatSessionManager
  // for the ChatGPT-style drawer. Registered BEFORE ChatSessionManager
  // so the lazy singleton can pick it up at first resolution.
  serviceLocator.registerLazySingleton<ChatSessionsDataSource>(
    () => ChatSessionsDataSource(
      dio: Dio(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      secureStorageService: serviceLocator<SecureStorageService>(),
      baseUrl: dotenv.env['CHAT_GATEWAY_URL'] ?? endpointRegistry.httpChatAgent,
    ),
  );

  // Chat Session Manager (shared by AI Chat and Microservice Chat)
  serviceLocator.registerLazySingleton<ChatSessionManager>(
    () => ChatSessionManager(
      secureStorageService: serviceLocator<SecureStorageService>(),
      sessionsDataSource: serviceLocator<ChatSessionsDataSource>(),
    ),
  );

  // ChatSessionsCubit — drives the drawer. Factory because each chat
  // screen mounts its own provider so the cubit lifecycle matches the
  // screen's. Manager is a singleton so all instances share the same
  // session-list / current-id streams.
  serviceLocator.registerFactory<ChatSessionsCubit>(
    () => ChatSessionsCubit(manager: serviceLocator<ChatSessionManager>()),
  );

  // Data Sources - Use HTTP to call Chat Agent Gateway directly
  // Architecture: Flutter HTTP -> Chat Agent Gateway (port 3011)
  // Chat Agent Gateway handles: authentication, chat history storage, context injection, LLM routing
  serviceLocator.registerLazySingleton<IAiChatDataSource>(
    () => HttpAiChatDataSource(
      dio: Dio(BaseOptions(
        baseUrl:
            dotenv.env['CHAT_GATEWAY_URL'] ?? endpointRegistry.httpChatAgent,
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(
            seconds: 75), // Agent may take 55s (tool calls + OpenAI retries)
        sendTimeout: const Duration(seconds: 30),
        headers: {'Content-Type': 'application/json'},
      )),
      secureStorageService: serviceLocator<SecureStorageService>(),
      accountManager: serviceLocator<AccountManager>(),
      localeManager: serviceLocator<LocaleManager>(),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<IAiChatRepository>(
    () => AiChatRepositoryImpl(dataSource: serviceLocator<IAiChatDataSource>()),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => ProcessChatUseCase(serviceLocator<IAiChatRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetAIChatHistoryUseCase(serviceLocator<IAiChatRepository>()));

  // Blocs/Cubits
  // Register as Factory because it depends on another Cubit (Auth)
  serviceLocator.registerFactory(() => AIChatCubit(
        processChatUseCase: serviceLocator<ProcessChatUseCase>(),
        getAIChatHistoryUseCase: serviceLocator<GetAIChatHistoryUseCase>(),
        chatSessionManager: serviceLocator<ChatSessionManager>(),
      ));

  // ================== Feature: Gift Cards ==================

  // Data Sources
  // gRPC only. There is no mock fallback in any build mode.
  //
  // The debug-only fallback that used to sit here served a 585-line fabricated
  // catalogue with a built-in 10% failure rate. Release builds already
  // rethrew, but gift-card money flows are exercised against prod on DEBUG
  // prod-flavor builds — so the one configuration where the fallback stayed
  // live was the one used to validate real purchases and sales. A gRPC client
  // that fails to construct must fail loudly everywhere, not quietly hand back
  // invented brands, denominations and rates.
  serviceLocator.registerLazySingleton<IGiftCardRemoteDataSource>(
    () => GiftCardRemoteDataSourceGrpc(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'financialGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<IGiftCardRepository>(
    () => GiftCardRepositoryImpl(
      remoteDataSource: serviceLocator<IGiftCardRemoteDataSource>(),
    ),
  );

  // Use cases for this feature were removed — every screen drives the
  // GiftCardCubit directly (which wraps IGiftCardRepository), so the
  // single-method use-case wrappers were dead DI registrations.

  // Blocs/Cubits
  serviceLocator.registerFactory(
    () => GiftCardCubit(
      repository: serviceLocator<IGiftCardRepository>(),
      cacheManager: serviceLocator<SWRCacheManager>(),
      mutationQueue: serviceLocator<MutationQueue>(),
    ),
  );

  // ================== Feature: Stocks ==================

  // Stocks gRPC Channel Manager - Uses Investment Gateway (see PORTS_CONFIG investment_gateway_grpc)
  serviceLocator.registerLazySingleton<GrpcChannelManager>(
    () => GrpcChannelManager(
      channel: serviceLocator<ClientChannel>(instanceName: 'investmentChannel'),
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );

  // Data Sources — default: gRPC via investment-gateway (investments.proto).
  // HTTP fallback must target investment-gateway REST (e.g. :9090/api/v1), not core-gateway.
  serviceLocator.registerLazySingleton<IStockRemoteDataSource>(
    () {
      final useHttp = dotenv.env['USE_STOCKS_HTTP']?.toLowerCase() == 'true';

      if (useHttp) {
        // NOT a like-for-like fallback. StockRemoteDataSourceRealImpl throws
        // UnimplementedError for alerts, stock analysis, trading sessions and
        // options, and returns empty lists for recommendations/trending. Flipping
        // USE_STOCKS_HTTP=true therefore BREAKS the price-alert flow (the create
        // dialog surfaces the failure via AlertsError) rather than degrading it.
        // It fails loudly, which is correct — but do not treat this branch as a
        // drop-in for the gRPC path.
        return StockRemoteDataSourceRealImpl(
          client: serviceLocator<http.Client>(),
          baseUrl: dotenv.env['STOCKS_API_URL'] ??
              dotenv.env['INVESTMENT_GATEWAY_HTTP_URL'] ??
              endpointRegistry.httpInvestment,
          secureStorage: serviceLocator<SecureStorageService>(),
        );
      }
      return StockRemoteDataSourceGrpcImpl(
        channelManager: serviceLocator<GrpcChannelManager>(),
      );
    },
  );

  // Repositories
  serviceLocator.registerLazySingleton<IStockRepository>(
    () => StockRepositoryImpl(
        remoteDataSource: serviceLocator<IStockRemoteDataSource>()),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => GetStocksUseCase(serviceLocator<IStockRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetPortfolioUseCase(serviceLocator<IStockRepository>()));
  serviceLocator.registerLazySingleton(
      () => PlaceOrderUseCase(serviceLocator<IStockRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetWatchlistsUseCase(serviceLocator<IStockRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => StockCubit(
        getStocksUseCase: serviceLocator<GetStocksUseCase>(),
        getPortfolioUseCase: serviceLocator<GetPortfolioUseCase>(),
        placeOrderUseCase: serviceLocator<PlaceOrderUseCase>(),
        getWatchlistsUseCase: serviceLocator<GetWatchlistsUseCase>(),
        repository: serviceLocator<IStockRepository>(),
        cacheManager: serviceLocator<SWRCacheManager>(),
      ));

  // ================== Feature: Crypto ==================

  // gRPC Client - Uses Investment Gateway (8090) with auth
  serviceLocator.registerLazySingleton<CryptoGrpcClient>(
    () => CryptoGrpcClient(
      channel: serviceLocator<ClientChannel>(instanceName: 'investmentChannel'),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Data Sources
  serviceLocator.registerLazySingleton<CryptoRemoteDataSource>(
    () => CryptoRemoteDataSourceImpl(
      grpcClient: serviceLocator<CryptoGrpcClient>(),
      localeManager: serviceLocator<LocaleManager>(),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<CryptoRepository>(
    () => CryptoRepositoryImpl(
      remoteDataSource: serviceLocator<CryptoRemoteDataSource>(),
      grpcClient: serviceLocator<CryptoGrpcClient>(),
      localeManager: serviceLocator<LocaleManager>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => CryptoCubit(
        repository: serviceLocator<CryptoRepository>(),
      ));

  // Crypto runtime config cubit — single source of truth for min orders,
  // currency decimals, quick amounts, default spread, supported currencies.
  // Lazy singleton so any screen can `read<CryptoConfigCubit>()` and get the
  // same snapshot (PR5d.5).
  serviceLocator
      .registerLazySingleton<CryptoConfigCubit>(() => CryptoConfigCubit(
            client: serviceLocator<CryptoGrpcClient>(),
          ));

  // PR6 — Send-crypto cubit. Factory because each Send flow gets its own
  // state machine; screens dispose on pop.
  serviceLocator.registerFactory<CryptoWithdrawCubit>(() => CryptoWithdrawCubit(
        client: serviceLocator<CryptoGrpcClient>(),
      ));

  // ================== Feature: Multi-Asset (T-Bills, Mutual Funds, FX Quotes) ==================

  serviceLocator.registerLazySingleton<IMultiAssetDataSource>(
    () => MultiAssetDataSourceImpl(
      client: serviceLocator<http.Client>(),
      getToken: () async {
        final token =
            await serviceLocator<SecureStorageService>().getAccessToken();
        return token ?? '';
      },
    ),
  );

  serviceLocator.registerFactory(() => MultiAssetCubit(
        dataSource: serviceLocator<IMultiAssetDataSource>(),
      ));

  // ================== Feature: Crowdfund ==================

  // gRPC Data Source
  serviceLocator.registerLazySingleton<CrowdfundGrpcDataSource>(
    () => CrowdfundGrpcDataSource(
      client: serviceLocator<crowdfund_grpc.CrowdfundServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<CrowdfundRepository>(
    () => CrowdfundRepositoryImpl(
      serviceLocator<CrowdfundGrpcDataSource>(),
    ),
  );

  // PDF Service
  serviceLocator.registerLazySingleton<CrowdfundPdfService>(
    () => CrowdfundPdfService(),
  );

  // Share-link helper. Reads the configurable share base URL (mirrored
  // from the admin dashboard's crowdfund Configuration tab) and exposes
  // shareUrlFor(id) to UI consumers.
  serviceLocator.registerLazySingleton<CrowdfundShareService>(
    () => CrowdfundShareService(),
  );

  // Lazy AI donor-rating service. Posts to chat-agent-gateway only when
  // the donor detail modal opens — never during the donations list paint.
  serviceLocator.registerLazySingleton<CrowdfundDonorRatingService>(
    () => CrowdfundDonorRatingService(
      dio: serviceLocator<Dio>(),
      baseUrl: dotenv.env['CHAT_GATEWAY_URL'] ?? endpointRegistry.httpChatAgent,
      getAccessToken: () async {
        final token =
            await serviceLocator<SecureStorageService>().getAccessToken();
        return token ?? '';
      },
    ),
  );

  // Report Service (for AI-generated campaign reports)
  serviceLocator.registerLazySingleton<CrowdfundReportService>(
    () => CrowdfundReportService(
      dio: serviceLocator<Dio>(),
      baseUrl: dotenv.env['CHAT_GATEWAY_URL'] ?? endpointRegistry.httpChatAgent,
      getAccessToken: () async {
        final token =
            await serviceLocator<SecureStorageService>().getAccessToken();
        return token ?? '';
      },
      getUserId: () => '', // User ID is extracted from auth token server-side
    ),
  );

  // Group Account Report Service (for AI-generated group reports)
  serviceLocator.registerLazySingleton<GroupAccountReportService>(
    () => GroupAccountReportService(
      dio: serviceLocator<Dio>(),
      baseUrl: dotenv.env['CHAT_GATEWAY_URL'] ?? endpointRegistry.httpChatAgent,
      getAccessToken: () async {
        final token =
            await serviceLocator<SecureStorageService>().getAccessToken();
        return token ?? '';
      },
      getUserId: () => '', // User ID is extracted from auth token server-side
    ),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => CreateCrowdfundUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetCrowdfundUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => ListCrowdfundsUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => SearchCrowdfundsUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => UpdateCrowdfundUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => DeleteCrowdfundUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => CancelCrowdfundUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => ListCrowdfundRefundsUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => MakeDonationUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetCrowdfundDonationsUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetUserDonationsUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GenerateDonationReceiptUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetUserReceiptsUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetCrowdfundStatisticsUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetCrowdfundLeaderboardUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetMyCrowdfundsUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      WithdrawFromCrowdfundUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetCrowdfundWithdrawalFeeQuoteUseCase(
          serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetCampaignWalletBalanceUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      ListCrowdfundCustomCategoriesUseCase(
          serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      AddCrowdfundCustomCategoryUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      DeleteCrowdfundCustomCategoryUseCase(
          serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      ConnectNotificationChannelUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      DisconnectNotificationChannelUseCase(
          serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetNotificationChannelsUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      UpdateNotificationChannelUseCase(serviceLocator<CrowdfundRepository>()));
  serviceLocator.registerLazySingleton(() =>
      TestNotificationChannelUseCase(serviceLocator<CrowdfundRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => LeaderboardCubit(
        getCrowdfundLeaderboardUseCase:
            serviceLocator<GetCrowdfundLeaderboardUseCase>(),
        cacheManager: serviceLocator<SWRCacheManager>(),
      ));

  serviceLocator.registerFactory(() => CrowdfundCubit(
        createCrowdfundUseCase: serviceLocator<CreateCrowdfundUseCase>(),
        getCrowdfundUseCase: serviceLocator<GetCrowdfundUseCase>(),
        listCrowdfundsUseCase: serviceLocator<ListCrowdfundsUseCase>(),
        searchCrowdfundsUseCase: serviceLocator<SearchCrowdfundsUseCase>(),
        updateCrowdfundUseCase: serviceLocator<UpdateCrowdfundUseCase>(),
        deleteCrowdfundUseCase: serviceLocator<DeleteCrowdfundUseCase>(),
        cancelCrowdfundUseCase: serviceLocator<CancelCrowdfundUseCase>(),
        listCrowdfundRefundsUseCase:
            serviceLocator<ListCrowdfundRefundsUseCase>(),
        makeDonationUseCase: serviceLocator<MakeDonationUseCase>(),
        getCrowdfundDonationsUseCase:
            serviceLocator<GetCrowdfundDonationsUseCase>(),
        getUserDonationsUseCase: serviceLocator<GetUserDonationsUseCase>(),
        generateDonationReceiptUseCase:
            serviceLocator<GenerateDonationReceiptUseCase>(),
        getUserReceiptsUseCase: serviceLocator<GetUserReceiptsUseCase>(),
        getCrowdfundStatisticsUseCase:
            serviceLocator<GetCrowdfundStatisticsUseCase>(),
        getMyCrowdfundsUseCase: serviceLocator<GetMyCrowdfundsUseCase>(),
        withdrawFromCrowdfundUseCase:
            serviceLocator<WithdrawFromCrowdfundUseCase>(),
        getCrowdfundWithdrawalFeeQuoteUseCase:
            serviceLocator<GetCrowdfundWithdrawalFeeQuoteUseCase>(),
        getCampaignWalletBalanceUseCase:
            serviceLocator<GetCampaignWalletBalanceUseCase>(),
        listCrowdfundCustomCategoriesUseCase:
            serviceLocator<ListCrowdfundCustomCategoriesUseCase>(),
        addCrowdfundCustomCategoryUseCase:
            serviceLocator<AddCrowdfundCustomCategoryUseCase>(),
        deleteCrowdfundCustomCategoryUseCase:
            serviceLocator<DeleteCrowdfundCustomCategoryUseCase>(),
        connectNotificationChannelUseCase:
            serviceLocator<ConnectNotificationChannelUseCase>(),
        disconnectNotificationChannelUseCase:
            serviceLocator<DisconnectNotificationChannelUseCase>(),
        getNotificationChannelsUseCase:
            serviceLocator<GetNotificationChannelsUseCase>(),
        updateNotificationChannelUseCase:
            serviceLocator<UpdateNotificationChannelUseCase>(),
        testNotificationChannelUseCase:
            serviceLocator<TestNotificationChannelUseCase>(),
        reportService: serviceLocator<CrowdfundReportService>(),
        cacheManager: serviceLocator<SWRCacheManager>(),
      ));

  // ================== Feature: Portfolio ==================

  // Repositories - Using gRPC implementation for backend integration
  serviceLocator.registerLazySingleton<PortfolioRepository>(
    () => PortfolioRepositoryGrpcImpl(
      // PortfolioService is registered on the investment-gateway (50072), not
      // commerce — it aggregates the user's stocks + crypto + investments.
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'investmentGrpcClient'),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => PortfolioCubit(
        repository: serviceLocator<PortfolioRepository>(),
      ));

  // ================== Feature: Invoice ==================
  // Invoice services now route through Banking Gateway (50077) instead of Commerce Gateway (50071)

  // Create a dedicated GrpcClient for invoice services using the Banking Gateway channel
  final invoiceGrpcClient = GrpcClient(
    channel: serviceLocator<ClientChannel>(instanceName: 'bankingChannel'),
    secureStorage: serviceLocator<FlutterSecureStorage>(),
    callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
  );
  await invoiceGrpcClient.initialize();
  serviceLocator.registerLazySingleton<GrpcClient>(
    () => invoiceGrpcClient,
    instanceName: 'invoiceGrpcClient',
  );

  // Repositories - Using gRPC implementation for backend integration
  serviceLocator.registerLazySingleton<InvoiceRepository>(
    () => InvoiceRepositoryGrpcImpl(
      grpcClient: serviceLocator<GrpcClient>(instanceName: 'invoiceGrpcClient'),
      currentUserId:
          '', // User ID is extracted from auth token in grpcClient.callOptions
    ),
  );

  // Shared refresh notifier (singleton) — bridges cubit instances across routes
  serviceLocator.registerLazySingleton(() => InvoiceRefreshNotifier());

  // Blocs/Cubits
  serviceLocator.registerFactory(() => InvoiceCubit(
        repository: serviceLocator<InvoiceRepository>(),
        cacheManager: serviceLocator<SWRCacheManager>(),
        mutationQueue: serviceLocator<MutationQueue>(),
        // User ID is now set dynamically via setUserId() from auth state
      ));

  // ================== Feature: Tagged Invoice ==================

  // Repositories - Using gRPC implementation via Banking Gateway
  serviceLocator.registerLazySingleton<TaggedInvoiceRepository>(
    () => TaggedInvoiceRepositoryGrpcImpl(
      grpcClient: serviceLocator<GrpcClient>(instanceName: 'invoiceGrpcClient'),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => TaggedInvoiceCubit(
        repository: serviceLocator<TaggedInvoiceRepository>(),
      ));

  // ================== Feature: Tag Pay ==================

  // Repositories - Using gRPC implementation for backend integration
  // User search is decoupled from TagPay - uses AuthServiceClient via core-gateway
  serviceLocator.registerLazySingleton<TagPayRepository>(
    () => TagPayRepositoryGrpcImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
      authServiceClient: serviceLocator<auth_proto.AuthServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      // So a typed account number finds its owner here too — the directory
      // search cannot, because auth-service's users table holds no account
      // numbers.
      accountLookup: serviceLocator<LazervaultAccountLookup>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => TagPayCubit(
        repository: serviceLocator<TagPayRepository>(),
        mutationQueue: serviceLocator<MutationQueue>(),
      ));

  // ================== Feature: Escrow ==================
  // Routed via commerce-gateway (EscrowService). Buyer funds a deal into the
  // ESCROW_POOL; seller delivers; buyer validates → release to seller.
  serviceLocator.registerLazySingleton<EscrowRepository>(
    () => EscrowRepositoryGrpcImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );
  serviceLocator.registerFactory(() => EscrowCubit(
        repository: serviceLocator<EscrowRepository>(),
        grpcClient:
            serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
      ));

  // ================== Financial Gateway GrpcClient (50071) ==================
  // Serves: Invoice, GroupAccount, QRPay, IDPay, Portfolio, LockFunds, GiftCards
  // This distributes load across two gateways — commerce handles bill payments,
  // TagPay AND SplitBill (social P2P; see the Split Bills feature below, which is
  // registered on commerce alongside TagPay); financial handles the rest.
  // NOTE: SplitBill is NOT on financial — it is a commerce-gateway service.
  final financialGrpcClient = GrpcClient(
    channel: serviceLocator<ClientChannel>(instanceName: 'financialChannel'),
    secureStorage: serviceLocator<FlutterSecureStorage>(),
    callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
  );
  await financialGrpcClient.initialize();
  serviceLocator.registerLazySingleton<GrpcClient>(
    () => financialGrpcClient,
    instanceName: 'financialGrpcClient',
  );

  // ================== Feature: Split Bills ==================
  // Routes to commerce-gateway (50061) — split_bill.SplitBillService is
  // registered there alongside TagPay (see services/commerce-gateway/main.go).
  // Previously this was wired to financial-gateway but no gateway had the
  // service registered, producing "unknown service split_bill.SplitBillService"
  // dispatch errors on every list/create/pay call.

  serviceLocator.registerLazySingleton<SplitBillRepository>(
    () => SplitBillRepositoryGrpcImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  serviceLocator.registerFactory(() => SplitBillCubit(
        repository: serviceLocator<SplitBillRepository>(),
      ));

  // Singleton count cubit backing the "Split Bills" quick-action badge. Counts
  // incoming active split bills where the current user is a pending co-payer.
  serviceLocator.registerLazySingleton<SplitBillCountCubit>(
    () => SplitBillCountCubit(
      repository: serviceLocator<SplitBillRepository>(),
    ),
  );

  // Cross-service pending-payables aggregator: drives the service-tile count
  // badges AND the launch-time "payments waiting" prompt. Registered after the
  // three repositories it fans out to. Lazy, so nothing is fetched until a
  // dashboard actually asks.
  serviceLocator.registerLazySingleton<PendingActionsCubit>(
    () => PendingActionsCubit(
      tagPayRepository: serviceLocator<TagPayRepository>(),
      invoiceRepository: serviceLocator<TaggedInvoiceRepository>(),
      splitBillRepository: serviceLocator<SplitBillRepository>(),
      // Request sources: invitations and connection requests. Fetched in a
      // second wave after the payment sources, so the launch prompt is not
      // gated on all six round-trips.
      familyRepository: serviceLocator<FamilyAccountRepository>(),
      groupRepository: serviceLocator<GroupAccountRepository>(),
      chatRepository: serviceLocator<P2PChatRepository>(),
    ),
  );

  // Singleton unread-count cubit backing the dashboard notification-bell badge.
  // Reads the authoritative `unread_count` from the same core-gateway
  // notifications surface the feed uses; cleared when the user opens the feed.
  serviceLocator.registerLazySingleton<NotificationBadgeCubit>(
    () => NotificationBadgeCubit(
      dataSource: NotificationsRemoteDataSource(
        secureStorage: serviceLocator<SecureStorageService>(),
        accountManager: serviceLocator<AccountManager>(),
        localeManager: serviceLocator<LocaleManager>(),
      ),
    ),
  );

  // ================== Feature: Wallet Transfer (own accounts) ==================

  serviceLocator.registerFactory(() => WalletTransferCubit(
        paymentsTransferDataSource:
            serviceLocator<IPaymentsTransferDataSource>(),
      ));

  // ================== Feature: QR Pay ==================

  // Data Sources
  serviceLocator.registerLazySingleton<QRPaymentRemoteDataSource>(
    () => QRPaymentRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'financialGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<QRPaymentRepository>(
    () => QRPaymentRepositoryImpl(
      remoteDataSource: serviceLocator<QRPaymentRemoteDataSource>(),
    ),
  );

  // Realtime WS overlay for the QR generator. Registered as a factory so
  // each cubit instance gets a fresh stream — multiple display screens
  // open in nav stack would otherwise share + close each other's channel.
  serviceLocator.registerFactory<QrPayWebSocketService>(
    () => QrPayWebSocketService(),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => QRPaymentCubit(
        repository: serviceLocator<QRPaymentRepository>(),
        wsService: serviceLocator<QrPayWebSocketService>(),
      ));

  // ================== Feature: IDPay ==================

  // Data Sources
  // IDPay service is registered on commerce-gateway (port 50061), not
  // financial-gateway. nginx-grpc-tls routes /pb.IDPayService/* to
  // commerce_grpc. Wiring this to financialGrpcClient previously caused
  // every ID-pay call to return UNIMPLEMENTED → "Service temporarily
  // unavailable" → all ID-pay screens broken in production.
  serviceLocator.registerLazySingleton<IDPayRemoteDataSource>(
    () => IDPayRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<IDPayRepository>(
    () => IDPayRepositoryImpl(
      remoteDataSource: serviceLocator<IDPayRemoteDataSource>(),
    ),
  );

  // WebSocket service for realtime IDPay completion notifications
  // (creator side). Same shape as QR + contactless services. Each
  // subscribe call mints a fresh transport so consecutive screen pushes
  // don't reuse a stale connection.
  serviceLocator.registerFactory<IDPayWebSocketService>(
    () => IDPayWebSocketService(),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => IDPayCubit(
        repository: serviceLocator<IDPayRepository>(),
        wsService: serviceLocator<IDPayWebSocketService>(),
      ));

  // ================== Feature: Contactless Payment (NFC) ==================
  // Uses dedicated Contactless Payment Gateway (port 50075)

  // Dedicated gRPC client for contactless payments via dedicated gateway
  final contactlessGrpcClient = GrpcClient(
    channel: serviceLocator<ClientChannel>(instanceName: 'contactlessChannel'),
    secureStorage: serviceLocator<FlutterSecureStorage>(),
    callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
  );
  await contactlessGrpcClient.initialize();

  // Repositories
  serviceLocator.registerLazySingleton<ContactlessPaymentRepository>(
    () => ContactlessPaymentRepositoryImpl(
      grpcClient: contactlessGrpcClient,
    ),
  );

  // Realtime WS overlay for the contactless receiver. Factory-scoped so
  // each cubit gets its own channel.
  serviceLocator.registerFactory<ContactlessWebSocketService>(
    () => ContactlessWebSocketService(),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => ContactlessPaymentCubit(
        repository: serviceLocator<ContactlessPaymentRepository>(),
        wsService: serviceLocator<ContactlessWebSocketService>(),
      ));

  // ================== Feature: Airtime ==================

  // Data Sources
  serviceLocator.registerLazySingleton<AirtimeLocalDataSource>(
    () => AirtimeLocalDataSourceImpl(),
  );

  serviceLocator.registerLazySingleton<AirtimeRemoteDataSource>(
    () => AirtimeRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  serviceLocator.registerLazySingleton<AirtimeBeneficiaryRemoteDataSource>(
    () => AirtimeBeneficiaryRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<AirtimeRepository>(
    () => AirtimeRepositoryImpl(
      localDataSource: serviceLocator<AirtimeLocalDataSource>(),
      remoteDataSource: serviceLocator<AirtimeRemoteDataSource>(),
      beneficiaryDataSource:
          serviceLocator<AirtimeBeneficiaryRemoteDataSource>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => AirtimeCubit(
        repository: serviceLocator<AirtimeRepository>(),
        secureStorage: serviceLocator<SecureStorageService>(),
        cacheManager: serviceLocator<SWRCacheManager>(),
        accountManager: serviceLocator<AccountManager>(),
      ));

  serviceLocator.registerFactory(() => AirtimeReminderCubit(
        repository: serviceLocator<AirtimeRepository>(),
      ));

  // ================== Feature: ePIN (Recharge card printing) ==================

  serviceLocator.registerLazySingleton<EPinRemoteDataSource>(
    () => EPinRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  serviceLocator.registerLazySingleton<EPinRepository>(
    () => EPinRepositoryImpl(
      remoteDataSource: serviceLocator<EPinRemoteDataSource>(),
    ),
  );

  serviceLocator.registerFactory(() => EPinCubit(
        repository: serviceLocator<EPinRepository>(),
        accountManager: serviceLocator<AccountManager>(),
      ));

  // ================== Feature: Betting (Fund betting account) ==================

  serviceLocator.registerLazySingleton<BettingRemoteDataSource>(
    () => BettingRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  serviceLocator.registerLazySingleton<BettingRepository>(
    () => BettingRepositoryImpl(
      remoteDataSource: serviceLocator<BettingRemoteDataSource>(),
    ),
  );

  serviceLocator.registerFactory(() => BettingCubit(
        repository: serviceLocator<BettingRepository>(),
        accountManager: serviceLocator<AccountManager>(),
      ));

  // ================== Feature: Bulk SMS ==================
  // Routed via commerce-gateway (bulk-sms-service). Buy units + send/schedule
  // campaigns are the only money moves — both PIN-gated.
  serviceLocator.registerLazySingleton<BulkSmsRemoteDataSource>(
    () => BulkSmsRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  serviceLocator.registerLazySingleton<BulkSmsRepository>(
    () => BulkSmsRepositoryImpl(
      remoteDataSource: serviceLocator<BulkSmsRemoteDataSource>(),
    ),
  );

  serviceLocator.registerFactory(() => BulkSmsCubit(
        repository: serviceLocator<BulkSmsRepository>(),
      ));

  // ================== Feature: International Airtime ==================

  serviceLocator.registerLazySingleton<IntlAirtimeRemoteDatasource>(
    () => IntlAirtimeRemoteDatasourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  serviceLocator.registerFactory(() => IntlAirtimeCubit(
        datasource: serviceLocator<IntlAirtimeRemoteDatasource>(),
      ));

  // ================== Feature: Airtime to Cash ==================

  // Data Sources
  serviceLocator.registerLazySingleton<AirtimeToCashRemoteDataSource>(
    () => AirtimeToCashRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<AirtimeToCashRepository>(
    () => AirtimeToCashRepositoryImpl(
      remoteDataSource: serviceLocator<AirtimeToCashRemoteDataSource>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => AirtimeToCashCubit(
        repository: serviceLocator<AirtimeToCashRepository>(),
        secureStorage: serviceLocator<SecureStorageService>(),
        accountManager: serviceLocator<AccountManager>(),
      ));

  // ================== Feature: Electricity Bill Payment ==================

  // Data Sources
  serviceLocator.registerLazySingleton<ElectricityBillRemoteDataSource>(
    () => ElectricityBillRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<ElectricityBillRepository>(
    () => ElectricityBillRepositoryImpl(
      remoteDataSource: serviceLocator<ElectricityBillRemoteDataSource>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => ElectricityBillCubit(
        repository: serviceLocator<ElectricityBillRepository>(),
        cacheManager: serviceLocator<SWRCacheManager>(),
      ));

  serviceLocator.registerFactory(() => BeneficiaryCubit(
        repository: serviceLocator<ElectricityBillRepository>(),
      ));

  serviceLocator.registerFactory(() => AutoRechargeCubit(
        repository: serviceLocator<ElectricityBillRepository>(),
      ));

  serviceLocator.registerFactory(() => ReminderCubit(
        repository: serviceLocator<ElectricityBillRepository>(),
      ));

  // ================== Feature: Cable TV ==================

  // Data Sources
  serviceLocator.registerLazySingleton<CableTVRemoteDataSource>(
    () => CableTVRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<CableTVRepository>(
    () => CableTVRepositoryImpl(
      remoteDataSource: serviceLocator<CableTVRemoteDataSource>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => CableTVCubit(
        repository: serviceLocator<CableTVRepository>(),
      ));

  // Cable TV Beneficiaries / Auto-Recharge / Reminders
  serviceLocator.registerLazySingleton<CableTVBeneficiaryRemoteDataSource>(
    () => CableTVBeneficiaryRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );
  serviceLocator.registerFactory(() => CableTVBeneficiaryCubit(
        datasource: serviceLocator<CableTVBeneficiaryRemoteDataSource>(),
      ));
  serviceLocator.registerFactory(() => CableTVAutoRechargeCubit(
        datasource: serviceLocator<CableTVBeneficiaryRemoteDataSource>(),
      ));
  serviceLocator.registerFactory(() => CableTVReminderCubit(
        datasource: serviceLocator<CableTVBeneficiaryRemoteDataSource>(),
      ));

  // Water Bill Beneficiaries / Auto-Recharge / Reminders
  serviceLocator.registerLazySingleton<WaterBeneficiaryRemoteDataSource>(
    () => WaterBeneficiaryRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );
  serviceLocator.registerFactory(() => WaterBeneficiaryCubit(
        datasource: serviceLocator<WaterBeneficiaryRemoteDataSource>(),
      ));
  serviceLocator.registerFactory(() => WaterAutoRechargeCubit(
        datasource: serviceLocator<WaterBeneficiaryRemoteDataSource>(),
      ));
  serviceLocator.registerFactory(() => WaterReminderCubit(
        datasource: serviceLocator<WaterBeneficiaryRemoteDataSource>(),
      ));

  // ================== Feature: Education PINs ==================

  // Data Sources
  serviceLocator.registerLazySingleton<EducationRemoteDataSource>(
    () => EducationRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<EducationRepository>(
    () => EducationRepositoryImpl(
      remoteDataSource: serviceLocator<EducationRemoteDataSource>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => EducationCubit(
        repository: serviceLocator<EducationRepository>(),
      ));

  // Education beneficiaries + reminders — separate gRPC surface sharing
  // the commerce channel. Datasource is a lazy singleton so the two
  // cubits below share one client instance.
  serviceLocator.registerLazySingleton<EducationBeneficiaryRemoteDataSource>(
    () => EducationBeneficiaryRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );
  serviceLocator.registerFactory(() => EducationBeneficiaryCubit(
        datasource: serviceLocator<EducationBeneficiaryRemoteDataSource>(),
      ));
  serviceLocator.registerFactory(() => EducationReminderCubit(
        datasource: serviceLocator<EducationBeneficiaryRemoteDataSource>(),
      ));

  // ================== Feature: Water Bill ==================

  // Data Sources
  serviceLocator.registerLazySingleton<WaterBillRemoteDataSource>(
    () => WaterBillRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<WaterBillRepository>(
    () => WaterBillRepositoryImpl(
      remoteDataSource: serviceLocator<WaterBillRemoteDataSource>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => WaterBillCubit(
        repository: serviceLocator<WaterBillRepository>(),
      ));

  // ================== Feature: Internet Bill ==================

  // Data Sources
  serviceLocator.registerLazySingleton<InternetBillRemoteDataSource>(
    () => InternetBillRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<InternetBillRepository>(
    () => InternetBillRepositoryImpl(
      remoteDataSource: serviceLocator<InternetBillRemoteDataSource>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => InternetBillCubit(
        repository: serviceLocator<InternetBillRepository>(),
      ));

  // Internet-scoped beneficiaries + rollover (auto-recharge). Mirrors the
  // data-bundle DI shape — single shared datasource feeds two focused
  // cubits so each screen has a narrow state surface. Internet reminders
  // aren't wired yet (no UI).
  serviceLocator.registerLazySingleton<InternetBeneficiaryRemoteDataSource>(
    () => InternetBeneficiaryRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );
  serviceLocator.registerFactory(() => InternetBeneficiaryCubit(
        datasource: serviceLocator<InternetBeneficiaryRemoteDataSource>(),
      ));
  serviceLocator.registerFactory(() => InternetAutoRechargeCubit(
        datasource: serviceLocator<InternetBeneficiaryRemoteDataSource>(),
      ));
  serviceLocator.registerFactory(() => InternetReminderCubit(
        datasource: serviceLocator<InternetBeneficiaryRemoteDataSource>(),
      ));

  // ================== Feature: Data Bundles ==================

  // Data Sources
  serviceLocator.registerLazySingleton<DataBundlesRemoteDataSource>(
    () => DataBundlesRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<DataBundlesRepository>(
    () => DataBundlesRepositoryImpl(
      remoteDataSource: serviceLocator<DataBundlesRemoteDataSource>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => DataBundlesCubit(
        repository: serviceLocator<DataBundlesRepository>(),
      ));
  serviceLocator.registerFactory(() => AutoRenewCubit(
        repository: serviceLocator<DataBundlesRepository>(),
      ));

  // Data-scoped beneficiaries / rollover (auto-recharge) / reminders.
  // Mirrors the airtime feature DI shape — single shared datasource feeds
  // three focused cubits so each screen has a narrow state surface.
  serviceLocator.registerLazySingleton<DataBeneficiaryRemoteDataSource>(
    () => DataBeneficiaryRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );
  serviceLocator.registerFactory(() => DataBeneficiaryCubit(
        datasource: serviceLocator<DataBeneficiaryRemoteDataSource>(),
      ));
  serviceLocator.registerFactory(() => DataAutoRechargeCubit(
        datasource: serviceLocator<DataBeneficiaryRemoteDataSource>(),
      ));
  serviceLocator.registerFactory(() => DataReminderCubit(
        datasource: serviceLocator<DataBeneficiaryRemoteDataSource>(),
      ));

  // Intl data — Reloadly-backed consolidated flow. Uses the same
  // commerce gRPC client as local data; backend routes at
  // /api/v1/bills/intl-data/{operators,bundles,buy}.
  serviceLocator.registerLazySingleton<IntlDataRemoteDataSource>(
    () => IntlDataRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );
  serviceLocator.registerFactory(() => IntlDataCubit(
        remote: serviceLocator<IntlDataRemoteDataSource>(),
      ));

  // ================== Feature: Subscription Tracker ==================

  // Data Sources
  serviceLocator.registerLazySingleton<SubscriptionRemoteDataSource>(
    () => SubscriptionRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<ISubscriptionRepository>(
    () => SubscriptionRepositoryImpl(
      remoteDataSource: serviceLocator<SubscriptionRemoteDataSource>(),
    ),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
    () => GetActiveSubscriptionsUsecase(
        serviceLocator<ISubscriptionRepository>()),
  );
  serviceLocator.registerLazySingleton(
    () => GetSubscriptionSummaryUsecase(
        serviceLocator<ISubscriptionRepository>()),
  );
  serviceLocator.registerLazySingleton(
    () => GetSubscriptionSpendingUsecase(
        serviceLocator<ISubscriptionRepository>()),
  );

  // Cubits
  serviceLocator.registerFactory(() => SubscriptionTrackerCubit(
        getActiveSubscriptions: serviceLocator<GetActiveSubscriptionsUsecase>(),
        getSubscriptionSummary: serviceLocator<GetSubscriptionSummaryUsecase>(),
        getSubscriptionSpending:
            serviceLocator<GetSubscriptionSpendingUsecase>(),
      ));

  // ================== Screens / Presentation ==================
  serviceLocator
    ..registerFactory(() => DashboardScreen())
    ..registerFactory(() => NewCardScreen())
    ..registerFactory(() => CameraScanScreen())
    ..registerFactory(() => UploadImageScreen())
    ..registerFactory(() => SelectRecipientScreen())
    ..registerFactory(() => AddRecipientScreen())
    ..registerFactory(() => InvoiceListScreen())
    ..registerFactory(() => const CreateInvoiceCarousel())
    ..registerFactory(() => PayInvoiceScreen())
    ..registerFactoryParam<InvoiceDetailsScreen, String, void>(
        (invoiceId, _) => InvoiceDetailsScreen(invoiceId: invoiceId))
    ..registerFactoryParam<InputPinScreen, User, void>(
        (recipient, _) => InputPinScreen(recipient: recipient))
    ..registerFactory(() => LanguagesScreen())
    ..registerFactory(() => MyAccountScreen())
    ..registerFactory(() => SetFingerPrintScreen())
    ..registerFactory(() => ChangePinScreen())
    ..registerFactory(() => SignUpScreen())
    ..registerFactory(() => EmailSignInScreen())
    ..registerFactory(() => PasscodeSignInScreen())
    ..registerFactory(() => EnableBiometricAccessScreen())
    ..registerFactory(() => PasswordRecoveryScreen())
    ..registerFactory(() => CreateNewPasswordScreen())
    ..registerFactory(() => SelectCountryScreen())
    ..registerFactory(() => FacialBiometricVerificationScreen())
    ..registerFactory(() => FaceScanScreen())
    ..registerFactory(() => FacialLoginScreen())
    ..registerFactory(() => FlightsScreen())
    ..registerFactory(() => CBCurrencyExchangeScreen())
    ..registerFactory(() => CryptoFeature.CryptoScreen())
    ..registerFactoryParam<CryptoDetailScreen, Crypto, void>(
        (crypto, _) => CryptoDetailScreen(crypto: crypto))
    ..registerFactoryParam<CryptoChartDetailsScreen, Crypto, void>(
        (crypto, _) => CryptoChartDetailsScreen(crypto: crypto))
    ..registerFactoryParam<CurrencyDepositScreen, String, void>(
        (currencyCode, _) => CurrencyDepositScreen(currencyCode: currencyCode))
    ..registerFactory(() => GiftCardsScreen())
    ..registerFactory(() => MyGiftCardsScreen())
    ..registerFactoryParam<StockDetailsScreen, Stock, String?>(
        (stock, investCollectionId) => StockDetailsScreen(
              stock: stock,
              investCollectionId: investCollectionId,
            ))
    ..registerFactory(() => StockTradePaymentScreen())
    ..registerFactory(() => StockTradeReviewScreen())
    ..registerFactory(() => StockTradeReceiptScreen())
    ..registerFactoryParam<ReviewFundsTransferScreen, core_recipient.Recipient,
        void>((recipient, _) => ReviewFundsTransferScreen(recipient: recipient))
    ..registerFactoryParam<InitiateSendFundsScreen, RecipientModel, void>(
        (recipient, _) => InitiateSendFundsScreen(recipient: recipient))
    ..registerFactoryParam<TransferProofScreen, Map<String, dynamic>, void>(
        (transferDetails, _) =>
            TransferProofScreen(transferDetails: transferDetails))
    ..registerFactoryParam<SendFundReceiptScreen, Transaction, void>(
        (transaction, _) => SendFundReceiptScreen(transaction: transaction))
    ..registerFactory(() => ChatbotTransferScreen())
    ..registerFactory(() => TransferProcessingScreen())
    ..registerFactoryParam<DepositFundsScreen, Map<String, dynamic>, void>(
      (selectedCard, _) => DepositFundsScreen(selectedCard: selectedCard),
    )
    ..registerFactoryParam<WithdrawFundsScreen, Map<String, dynamic>, void>(
      (selectedCard, _) => WithdrawFundsScreen(selectedCard: selectedCard),
    )
    ..registerFactoryParam<StockChartDetailsScreen, Stock, void>(
        (stock, _) => StockChartDetailsScreen(stock: stock))
    ..registerFactory(() => InvestmentsScreen());

  // ================== Screens / Presentation - Group Account ==================
  serviceLocator.registerFactory(() => GroupAccountListScreen());

  // ================== Screens / Presentation - Insurance ==================
  serviceLocator.registerFactory(() => InsuranceListScreen());

  // Make sure AuthenticationCubit is registered first, e.g.:
  // serviceLocator.registerLazySingleton(() => AuthenticationCubit(...));

  // ================== Feature: Voice ==================

  // NOTE: the legacy VoiceGrpcClient (StartVoiceSessionRequest carried only
  // serviceName+language, no account/locale) has been removed. All voice now
  // flows through VoiceCommandSheet → VoiceSessionCubit → /voice/session/start,
  // which passes the active account + active locale and connects to LiveKit.

  // Register VoiceSessionCubit and inject AuthenticationCubit:
  serviceLocator.registerLazySingleton<VoiceSessionCubit>(
    () => VoiceSessionCubit(),
  );

  // Voice Chat History Cubit - tracks conversation messages during voice sessions
  serviceLocator.registerLazySingleton<VoiceChatHistoryCubit>(
    () => VoiceChatHistoryCubit(),
  );

  // Voice Settings Service and Cubit
  serviceLocator.registerLazySingleton<VoiceSettingsService>(
    () => VoiceSettingsService(),
  );

  // Single source of truth for the voice talk mode. The mode previously lived
  // in three unsynchronised places (sheet setState, session cubit, persisted
  // settings), so changing it in Settings never reached the cubit and the mic
  // stayed in continuous mode whatever the user picked.
  serviceLocator.registerLazySingleton<VoiceTalkModeController>(
    () => VoiceTalkModeController(serviceLocator<VoiceSettingsService>()),
  );

  serviceLocator.registerFactory<VoiceSettingsCubit>(
    () => VoiceSettingsCubit(serviceLocator<VoiceSettingsService>()),
  );

  // Voice Enrollment Repository - with real gRPC backend integration
  serviceLocator.registerLazySingleton<VoiceEnrollmentRepository>(
    () => VoiceEnrollmentRepositoryImpl(
      serviceLocator<SecureStorageService>(),
    ),
  );

  // Voice Enrollment Cubit - registered as Factory for fresh instances
  serviceLocator.registerFactory<VoiceEnrollmentCubit>(
    () => VoiceEnrollmentCubit(
      serviceLocator<VoiceEnrollmentRepository>(),
    ),
  );

  // ================== Feature: Pay Invoice ==================

  // Data Sources
  serviceLocator.registerLazySingleton<PayInvoiceLocalDataSource>(
    () => PayInvoiceLocalDataSourceImpl(),
  );

  // Repositories - Using gRPC implementation for backend integration (Financial Gateway)
  serviceLocator.registerLazySingleton<PayInvoiceRepository>(
    () => PayInvoiceRepositoryGrpcImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'financialGrpcClient'),
      currentUserId:
          '', // User ID is extracted from auth token in grpcClient.callOptions
      invoiceRepository: serviceLocator<InvoiceRepository>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory<PayInvoiceCubit>(
    () => PayInvoiceCubit(repository: serviceLocator<PayInvoiceRepository>()),
  );

  // ================== Feature: AI Scan to Pay ==================

  // Data Sources - Using Remote (gRPC) implementation
  serviceLocator.registerLazySingleton<AiScanRemoteDataSource>(
    () => AiScanRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
      httpClient: serviceLocator<http.Client>(),
      secureStorage: serviceLocator<SecureStorageService>(),
      // Host-only base: the bank-scan OCR route is `/scan/bank-details` at the
      // ROOT of the chat-agent-gateway (cloudflared routes ^/scan -> 3011), NOT
      // under /chat. Prefer host-only CHAT_GATEWAY_URL / HTTP_API_HOST so we
      // don't produce a doubled `/chat/scan/...` (was 404).
      chatGatewayBaseUrl: dotenv.env['CHAT_GATEWAY_BASE_URL'] ??
          dotenv.env['CHAT_GATEWAY_URL'] ??
          dotenv.env['HTTP_API_HOST'] ??
          // Tier-derived host (dev.lazervault.app / staging / api.lazervault.app)
          // — NEVER a hard-coded dev host, or a prod build with no dotenv override
          // would silently dial dev. `.origin` strips the /api/v1 path (the /scan
          // OCR route lives at the gateway root).
          Uri.parse(endpointRegistry.httpCore).origin,
      // Explicit core-payments REST base URL — used by
      // processBankDetailsPayment to POST /api/v1/payments/bank-details.
      // Previously this was derived by port-swapping the chat gateway
      // URL ('3011' → '8080'), which broke whenever the chat gateway
      // lived on a different port (staging tunnel on 443 etc).
      corePaymentsBaseUrl: dotenv.env['CORE_PAYMENTS_BASE_URL'],
      // Preferred image_url upload for the unified analyzeScan() OCR call.
      bankScanUploadService: serviceLocator<BankScanUploadService>(),
    ),
  );

  // Repositories - Using gRPC implementation
  serviceLocator.registerLazySingleton<AiScanRepository>(
    () => AiScanRepositoryImpl(
      remoteDataSource: serviceLocator<AiScanRemoteDataSource>(),
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'commerceGrpcClient'),
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => StartScanSessionUseCase(serviceLocator<AiScanRepository>()));
  serviceLocator.registerLazySingleton(
      () => ProcessScanUseCase(serviceLocator<AiScanRepository>()));
  serviceLocator.registerLazySingleton(
      () => AiChatUseCase(serviceLocator<AiScanRepository>()));
  serviceLocator.registerLazySingleton(
      () => GeneratePaymentUseCase(serviceLocator<AiScanRepository>()));
  serviceLocator.registerLazySingleton(
      () => ProcessPaymentUseCase(serviceLocator<AiScanRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetScanHistoryUseCase(serviceLocator<AiScanRepository>()));
  serviceLocator.registerLazySingleton(
      () => ScanBankDetailsUseCase(serviceLocator<AiScanRepository>()));
  serviceLocator.registerLazySingleton(() =>
      ProcessBankDetailsPaymentUseCase(serviceLocator<AiScanRepository>()));

  // Cubit
  serviceLocator.registerFactory(() => AiScanCubit(
        startScanSessionUseCase: serviceLocator<StartScanSessionUseCase>(),
        processScanUseCase: serviceLocator<ProcessScanUseCase>(),
        aiChatUseCase: serviceLocator<AiChatUseCase>(),
        generatePaymentUseCase: serviceLocator<GeneratePaymentUseCase>(),
        processPaymentUseCase: serviceLocator<ProcessPaymentUseCase>(),
        getScanHistoryUseCase: serviceLocator<GetScanHistoryUseCase>(),
        scanBankDetailsUseCase: serviceLocator<ScanBankDetailsUseCase>(),
        processBankDetailsPaymentUseCase:
            serviceLocator<ProcessBankDetailsPaymentUseCase>(),
        // Unified intelligent-scan dependencies.
        aiScanRepository: serviceLocator<AiScanRepository>(),
        qrPaymentRepository: serviceLocator<QRPaymentRepository>(),
        payInvoiceRepository: serviceLocator<PayInvoiceRepository>(),
        paymentsTransferDataSource:
            serviceLocator<IPaymentsTransferDataSource>(),
        profileRepository: serviceLocator<IProfileRepository>(),
      ));

  // ================== Feature: Group Account ==================

  // Data Sources
  serviceLocator.registerLazySingleton<GroupAccountRemoteDataSource>(
    () => GroupAccountGrpcDataSource(
      client: serviceLocator<GroupAccountServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // PayoutAssignmentService — wraps the receiver/manual-trigger RPCs.
  // Reuses the same gRPC client + auth options helper the data source
  // uses, so token refresh + interceptors are shared.
  serviceLocator.registerLazySingleton<PayoutAssignmentService>(
    () => PayoutAssignmentService(
      client: serviceLocator<GroupAccountServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<GroupAccountRepository>(
    () => GroupAccountRepositoryImpl(
        remoteDataSource: serviceLocator<GroupAccountRemoteDataSource>()),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => GetUserGroups(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetGroupById(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => CreateGroup(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => UpdateGroup(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => DeleteGroup(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetGroupMembers(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => AddMemberToGroup(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => UpdateMemberRole(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => RemoveMemberFromGroup(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => SearchUsers(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetGroupContributions(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetContributionById(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => CreateContribution(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => UpdateContribution(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => DeleteContribution(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => AddMembersToContribution(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetContributionMembers(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetContributionPayments(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => MakeContributionPayment(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => UpdatePaymentStatus(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GenerateReceipt(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetUserReceipts(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GenerateContributionTranscript(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetGroupStatistics(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetUserContributionStats(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetGroupActivityLogs(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetContributionActivityLogs(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      RemoveMemberFromContribution(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => RemoveContributionShadow(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => PreviewMemberExit(serviceLocator<GroupAccountRepository>()));
  // Per-user dashboard preferences: the persisted list order, and the
  // "delete from my list" hide/restore pair.
  serviceLocator.registerLazySingleton(
      () => SetDashboardOrder(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => HideDashboardItem(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => UnhideDashboardItem(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => OpenContribution(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetOverdueContributions(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetUserGroupsPage(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetGroupContributionsPage(serviceLocator<GroupAccountRepository>()));
  // Cycle history use cases.
  serviceLocator.registerLazySingleton(
      () => ListContributionCycles(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetContributionCycleDetails(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => RestartContribution(serviceLocator<GroupAccountRepository>()));
  // Savings-circle rounds: one use case covers the read, "go round again" and
  // "end the circle" — see ManageContributionRound for why it is not three.
  serviceLocator.registerLazySingleton(
      () => ManageContributionRound(serviceLocator<GroupAccountRepository>()));
  // Invite-first membership use cases (slice 5).
  serviceLocator.registerLazySingleton(
      () => InviteToGroup(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => RespondToGroupInvite(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => CancelGroupInvite(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => ListMyInvitations(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => ListGroupInvitations(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => ListPublicGroups(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetPublicGroup(serviceLocator<GroupAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => JoinPublicGroup(serviceLocator<GroupAccountRepository>()));

  // Blocs/Cubits - Use singleton to preserve user ID across screens
  serviceLocator.registerLazySingleton(() => GroupAccountCubit(
        getUserGroups: serviceLocator<GetUserGroups>(),
        getGroupById: serviceLocator<GetGroupById>(),
        createGroup: serviceLocator<CreateGroup>(),
        updateGroup: serviceLocator<UpdateGroup>(),
        deleteGroup: serviceLocator<DeleteGroup>(),
        getGroupMembers: serviceLocator<GetGroupMembers>(),
        addMemberToGroup: serviceLocator<AddMemberToGroup>(),
        updateMemberRole: serviceLocator<UpdateMemberRole>(),
        removeMemberFromGroup: serviceLocator<RemoveMemberFromGroup>(),
        searchUsers: serviceLocator<SearchUsers>(),
        getGroupContributions: serviceLocator<GetGroupContributions>(),
        getContributionById: serviceLocator<GetContributionById>(),
        createContribution: serviceLocator<CreateContribution>(),
        updateContribution: serviceLocator<UpdateContribution>(),
        deleteContribution: serviceLocator<DeleteContribution>(),
        addMembersToContribution: serviceLocator<AddMembersToContribution>(),
        getContributionMembers: serviceLocator<GetContributionMembers>(),
        getContributionPayments: serviceLocator<GetContributionPayments>(),
        makeContributionPayment: serviceLocator<MakeContributionPayment>(),
        updatePaymentStatus: serviceLocator<UpdatePaymentStatus>(),
        generateReceipt: serviceLocator<GenerateReceipt>(),
        getUserReceipts: serviceLocator<GetUserReceipts>(),
        generateContributionTranscript:
            serviceLocator<GenerateContributionTranscript>(),
        getGroupStatistics: serviceLocator<GetGroupStatistics>(),
        getUserContributionStats: serviceLocator<GetUserContributionStats>(),
        getGroupActivityLogs: serviceLocator<GetGroupActivityLogs>(),
        getContributionActivityLogs:
            serviceLocator<GetContributionActivityLogs>(),
        removeMemberFromContribution:
            serviceLocator<RemoveMemberFromContribution>(),
        removeContributionShadow: serviceLocator<RemoveContributionShadow>(),
        previewMemberExit: serviceLocator<PreviewMemberExit>(),
        setDashboardOrder: serviceLocator<SetDashboardOrder>(),
        hideDashboardItem: serviceLocator<HideDashboardItem>(),
        unhideDashboardItem: serviceLocator<UnhideDashboardItem>(),
        openContribution: serviceLocator<OpenContribution>(),
        getOverdueContributions: serviceLocator<GetOverdueContributions>(),
        getUserGroupsPage: serviceLocator<GetUserGroupsPage>(),
        getGroupContributionsPage: serviceLocator<GetGroupContributionsPage>(),
        listContributionCycles: serviceLocator<ListContributionCycles>(),
        getContributionCycleDetails:
            serviceLocator<GetContributionCycleDetails>(),
        restartContribution: serviceLocator<RestartContribution>(),
        manageContributionRound: serviceLocator<ManageContributionRound>(),
        inviteToGroup: serviceLocator<InviteToGroup>(),
        respondToGroupInvite: serviceLocator<RespondToGroupInvite>(),
        cancelGroupInvite: serviceLocator<CancelGroupInvite>(),
        listMyInvitations: serviceLocator<ListMyInvitations>(),
        listGroupInvitations: serviceLocator<ListGroupInvitations>(),
        listPublicGroups: serviceLocator<ListPublicGroups>(),
        getPublicGroup: serviceLocator<GetPublicGroup>(),
        joinPublicGroup: serviceLocator<JoinPublicGroup>(),
        reportService: serviceLocator<GroupAccountReportService>(),
      ));

  // DiscoveryCubit - Dashboard discovery carousel
  serviceLocator.registerFactory(() => DiscoveryCubit(
        listCrowdfunds: serviceLocator<ListCrowdfundsUseCase>(),
        listPublicGroups: serviceLocator<ListPublicGroups>(),
        getPublicGroup: serviceLocator<GetPublicGroup>(),
        joinPublicGroup: serviceLocator<JoinPublicGroup>(),
        cacheManager: serviceLocator<SWRCacheManager>(),
      ));

  // ================== Feature: Insurance ==================

  // Insurance GrpcClient - Uses Products Gateway (50078)
  final insuranceGrpcClient = GrpcClient(
    channel: serviceLocator<ClientChannel>(instanceName: 'productsChannel'),
    secureStorage: serviceLocator<FlutterSecureStorage>(),
    callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
  );
  await insuranceGrpcClient.initialize();
  serviceLocator.registerLazySingleton<GrpcClient>(
    () => insuranceGrpcClient,
    instanceName: 'insuranceGrpcClient',
  );

  // Data Sources - Using gRPC via Products Gateway
  serviceLocator.registerLazySingleton<InsuranceRemoteDataSource>(
    () => InsuranceRemoteDataSourceImpl(
      grpcClient:
          serviceLocator<GrpcClient>(instanceName: 'insuranceGrpcClient'),
    ),
  );

  // Repositories - Now using gRPC remote datasource
  serviceLocator.registerLazySingleton<InsuranceRepository>(
    () => InsuranceRepositoryImpl(
      remoteDataSource: serviceLocator<InsuranceRemoteDataSource>(),
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory<InsuranceCubit>(
    () => InsuranceCubit(
      repository: serviceLocator<InsuranceRepository>(),
      wsService: serviceLocator<BalanceWebSocketService>(),
    ),
  );

  serviceLocator.registerFactory<CreatePolicyCubit>(
    () => CreatePolicyCubit(
      repository: serviceLocator<InsuranceRepository>(),
      cacheManager: serviceLocator<SWRCacheManager>(),
      localeManager: serviceLocator<LocaleManager>(),
    ),
  );

  // Phase D — user-facing operational-API surfaces.
  serviceLocator.registerFactory<MyClaimsCubit>(
    () => MyClaimsCubit(
      serviceLocator<InsuranceRepository>(),
      wsService: serviceLocator<BalanceWebSocketService>(),
    ),
  );
  serviceLocator.registerFactory<PurchaseHistoryCubit>(
    () => PurchaseHistoryCubit(serviceLocator<InsuranceRepository>()),
  );

  // ================== Feature: Contact Sync ==================

  // Services
  serviceLocator.registerLazySingleton<ContactService>(
    () => ContactService(),
  );

  // Repositories
  serviceLocator.registerLazySingleton<ContactSyncRepository>(
    () => ContactSyncRepository(serviceLocator<ContactSyncServiceClient>()),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => SyncContactsUseCase(serviceLocator<ContactSyncRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetSyncedContactsUseCase(serviceLocator<ContactSyncRepository>()));
  serviceLocator.registerLazySingleton(() =>
      FindLazerVaultUsersUseCase(serviceLocator<ContactSyncRepository>()));
  serviceLocator.registerLazySingleton(() => ConvertContactToRecipientUseCase(
      serviceLocator<ContactSyncRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory<ContactSyncCubit>(
    () => ContactSyncCubit(
      syncContactsUseCase: serviceLocator<SyncContactsUseCase>(),
      getSyncedContactsUseCase: serviceLocator<GetSyncedContactsUseCase>(),
      findLazerVaultUsersUseCase: serviceLocator<FindLazerVaultUsersUseCase>(),
      convertContactToRecipientUseCase:
          serviceLocator<ConvertContactToRecipientUseCase>(),
      repository: serviceLocator<ContactSyncRepository>(),
      contactService: serviceLocator<ContactService>(),
    ),
  );

  // ================== Feature: Auto-Save ==================

  // Repositories
  serviceLocator.registerLazySingleton<IAutoSaveRepository>(
    () => AutoSaveRepositoryImpl(
      autoSaveServiceClient: serviceLocator<AutoSaveServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => CreateAutoSaveRuleUseCase(serviceLocator<IAutoSaveRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetAutoSaveRulesUseCase(serviceLocator<IAutoSaveRepository>()));
  serviceLocator.registerLazySingleton(
      () => UpdateAutoSaveRuleUseCase(serviceLocator<IAutoSaveRepository>()));
  serviceLocator.registerLazySingleton(
      () => ToggleAutoSaveRuleUseCase(serviceLocator<IAutoSaveRepository>()));
  serviceLocator.registerLazySingleton(
      () => DeleteAutoSaveRuleUseCase(serviceLocator<IAutoSaveRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetAutoSaveTransactionsUseCase(serviceLocator<IAutoSaveRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetAutoSaveStatisticsUseCase(serviceLocator<IAutoSaveRepository>()));
  serviceLocator.registerLazySingleton(
      () => TriggerAutoSaveUseCase(serviceLocator<IAutoSaveRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory(() => AutoSaveCubit(
        createAutoSaveRuleUseCase: serviceLocator<CreateAutoSaveRuleUseCase>(),
        getAutoSaveRulesUseCase: serviceLocator<GetAutoSaveRulesUseCase>(),
        updateAutoSaveRuleUseCase: serviceLocator<UpdateAutoSaveRuleUseCase>(),
        toggleAutoSaveRuleUseCase: serviceLocator<ToggleAutoSaveRuleUseCase>(),
        deleteAutoSaveRuleUseCase: serviceLocator<DeleteAutoSaveRuleUseCase>(),
        getAutoSaveTransactionsUseCase:
            serviceLocator<GetAutoSaveTransactionsUseCase>(),
        getAutoSaveStatisticsUseCase:
            serviceLocator<GetAutoSaveStatisticsUseCase>(),
        triggerAutoSaveUseCase: serviceLocator<TriggerAutoSaveUseCase>(),
        autoSaveRepository: serviceLocator<IAutoSaveRepository>(),
      ));

  // ================== Feature: Statistics ==================

  // Default GrpcClient — uses Commerce Gateway (50061) which serves:
  // UtilityPayments, ElectricityBill, TagPay, Invoices, GiftCards, QRPay, IDPay,
  // GroupAccounts, SplitBill, and all bill-payment features.
  // Previously pointed to Financial Gateway (50071) which only served exchange/lock-funds
  // and was never started by start_all_local_no_docker.sh, causing silent connection errors.
  final commerceGrpcClient = GrpcClient(
    channel: serviceLocator<ClientChannel>(instanceName: 'commerceChannel'),
    secureStorage: serviceLocator<FlutterSecureStorage>(),
    callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
  );
  await commerceGrpcClient.initialize();
  serviceLocator.registerLazySingleton<GrpcClient>(
    () => commerceGrpcClient,
    instanceName: 'commerceGrpcClient',
  );

  // Investment Gateway (50072) GrpcClient — serves Investments, Crypto,
  // Statistics, and Portfolio. The dashboard Portfolio card uses this so it
  // reaches PortfolioService where it's actually registered (investment-gateway
  // aggregates stocks + crypto + other investments).
  final investmentGrpcClient = GrpcClient(
    channel: serviceLocator<ClientChannel>(instanceName: 'investmentChannel'),
    secureStorage: serviceLocator<FlutterSecureStorage>(),
    callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
  );
  await investmentGrpcClient.initialize();
  serviceLocator.registerLazySingleton<GrpcClient>(
    () => investmentGrpcClient,
    instanceName: 'investmentGrpcClient',
  );

  // Repositories
  serviceLocator.registerLazySingleton<FinancialAnalyticsRepository>(
    () => FinancialAnalyticsRepository(
      grpcClient: serviceLocator<AccountsGrpcClient>(),
      accountManager: serviceLocator<AccountManager>(),
      localeManager: serviceLocator<LocaleManager>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerLazySingleton<StatisticsCubit>(
    () => StatisticsCubit(
      analyticsRepository: serviceLocator<FinancialAnalyticsRepository>(),
      bankingDataSource: serviceLocator<OpenBankingGrpcDataSource>(),
    ),
  );

  // Category Management Cubit (factory - new instance per screen)
  serviceLocator.registerFactory<CategoryManagementCubit>(
    () => CategoryManagementCubit(
      analyticsRepository: serviceLocator<FinancialAnalyticsRepository>(),
    ),
  );

  // Budget Feature - Budget Repository (via investment gateway gRPC proxy)
  // Note: StatisticsServiceClient is registered to use investmentChannel (port 50072)
  // which proxies gRPC calls to statistics-service (port 50069)
  serviceLocator.registerLazySingleton<BudgetRepository>(
    () => BudgetRepository(
      grpcClient: serviceLocator<statistics_grpc.StatisticsServiceClient>(),
      accountManager: serviceLocator<AccountManager>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );
  serviceLocator.registerLazySingleton<BudgetAIService>(
    () => BudgetAIService(
      dio: serviceLocator<Dio>(),
      baseUrl: dotenv.env['CHAT_GATEWAY_URL'] ?? endpointRegistry.httpChatAgent,
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );
  serviceLocator.registerLazySingleton<BudgetCubit>(
    () => BudgetCubit(
      budgetRepository: serviceLocator<BudgetRepository>(),
      budgetAIService: serviceLocator<BudgetAIService>(),
    ),
  );

  // ================== Feature: Cards ==================

  // Cards use Banking Gateway (port 50077) — create dedicated GrpcClient on bankingChannel
  final cardGrpcClient = GrpcClient(
    channel: serviceLocator<ClientChannel>(instanceName: 'bankingChannel'),
    secureStorage: serviceLocator<FlutterSecureStorage>(),
    callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
  );
  await cardGrpcClient.initialize();

  // Data Sources
  serviceLocator.registerLazySingleton<ICardRemoteDataSource>(
    () => CardRemoteDataSourceImpl(grpcClient: cardGrpcClient),
  );
  // Repositories
  serviceLocator.registerLazySingleton<ICardRepository>(
    () => CardRepositoryImpl(
        remoteDataSource: serviceLocator<ICardRemoteDataSource>()),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(
      () => CreateVirtualCardUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => CreateDisposableCardUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetUserCardsUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetCardDetailsUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => FreezeCardUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => UnfreezeCardUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => CancelCardUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => UpdateCardNicknameUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => UpdateCardSpendingLimitUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => SetDefaultCardUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => RequestPhysicalCardUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => SetCardPINUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => RevealCardPINUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => RevealCardDetailsUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => FundCardUseCase(serviceLocator<ICardRepository>()));
  serviceLocator.registerLazySingleton(
      () => WithdrawFromCardUseCase(serviceLocator<ICardRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory<CardCubit>(
    () => CardCubit(
      createVirtualCardUseCase: serviceLocator<CreateVirtualCardUseCase>(),
      createDisposableCardUseCase:
          serviceLocator<CreateDisposableCardUseCase>(),
      getUserCardsUseCase: serviceLocator<GetUserCardsUseCase>(),
      getCardDetailsUseCase: serviceLocator<GetCardDetailsUseCase>(),
      freezeCardUseCase: serviceLocator<FreezeCardUseCase>(),
      unfreezeCardUseCase: serviceLocator<UnfreezeCardUseCase>(),
      cancelCardUseCase: serviceLocator<CancelCardUseCase>(),
      updateCardNicknameUseCase: serviceLocator<UpdateCardNicknameUseCase>(),
      updateCardSpendingLimitUseCase:
          serviceLocator<UpdateCardSpendingLimitUseCase>(),
      setDefaultCardUseCase: serviceLocator<SetDefaultCardUseCase>(),
      requestPhysicalCardUseCase: serviceLocator<RequestPhysicalCardUseCase>(),
      setCardPINUseCase: serviceLocator<SetCardPINUseCase>(),
      revealCardPINUseCase: serviceLocator<RevealCardPINUseCase>(),
      revealCardDetailsUseCase: serviceLocator<RevealCardDetailsUseCase>(),
      fundCardUseCase: serviceLocator<FundCardUseCase>(),
      withdrawFromCardUseCase: serviceLocator<WithdrawFromCardUseCase>(),
    ),
  );

  // ================== Feature: Lock Funds ==================

  // Repositories
  serviceLocator.registerLazySingleton<LockFundsRepository>(
    () => LockFundsRepositoryImpl(
        grpcClient:
            serviceLocator<GrpcClient>(instanceName: 'financialGrpcClient')),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory<LockFundsCubit>(
    () => LockFundsCubit(
      serviceLocator<LockFundsRepository>(),
      wsService: serviceLocator<BalanceWebSocketService>(),
    ),
  );

  serviceLocator.registerFactory<CreateLockCubit>(
    () => CreateLockCubit(),
  );

  // ================== Feature: Family & Friends Account ==================

  // Dio client for HTTP requests to REST API
  serviceLocator.registerLazySingleton<Dio>(
    () => Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
    )),
  );

  // Remote Data Source (gRPC implementation)
  serviceLocator.registerLazySingleton<FamilyAccountRemoteDataSource>(
    () => FamilyAccountGrpcDataSource(
      client:
          serviceLocator<family_accounts_grpc.FamilyAccountsServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Paid family slots — capacity beyond the free allowance, billed monthly.
  // Separate from the family data source: this is billing, not family data.
  serviceLocator.registerLazySingleton<FamilySlotsDataSource>(
    () => FamilySlotsDataSource(
      client:
          serviceLocator<family_accounts_grpc.FamilyAccountsServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Repository
  serviceLocator.registerLazySingleton<FamilyAccountRepository>(
    () => FamilyAccountRepositoryImpl(
      remoteDataSource: serviceLocator<FamilyAccountRemoteDataSource>(),
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );

  // Use Cases
  serviceLocator.registerLazySingleton(() =>
      GetFamilyAccountsUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => GetFamilyAccountUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      CreateFamilyAccountUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => AddFamilyMemberUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      UpdateFamilyMemberUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      RemoveFamilyMemberUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      AcceptFamilyInvitationUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() => DeclineFamilyInvitationUseCase(
      serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetPendingInvitationsUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetFamilyTransactionsUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(
      () => AllocateFundsUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GenerateMemberCardUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      FreezeFamilyAccountUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      UnfreezeFamilyAccountUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      DeleteFamilyAccountUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      LeaveFamilyAccountUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() => ProcessMemberContributionUseCase(
      serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      SetupFamilyAccountUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() => UpdateFundDistributionModeUseCase(
      serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      UpdateFamilySettingsUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetMyInvitationHistoryUseCase(serviceLocator<FamilyAccountRepository>()));
  serviceLocator.registerLazySingleton(() =>
      GetSentInvitationsUseCase(serviceLocator<FamilyAccountRepository>()));

  // Blocs/Cubits
  serviceLocator.registerFactory<FamilyAccountCubit>(
    () => FamilyAccountCubit(
      getFamilyAccounts: serviceLocator<GetFamilyAccountsUseCase>(),
      getFamilyAccount: serviceLocator<GetFamilyAccountUseCase>(),
      createFamilyAccount: serviceLocator<CreateFamilyAccountUseCase>(),
      addFamilyMember: serviceLocator<AddFamilyMemberUseCase>(),
      updateFamilyMember: serviceLocator<UpdateFamilyMemberUseCase>(),
      removeFamilyMember: serviceLocator<RemoveFamilyMemberUseCase>(),
      acceptInvitationUseCase: serviceLocator<AcceptFamilyInvitationUseCase>(),
      declineInvitationUseCase:
          serviceLocator<DeclineFamilyInvitationUseCase>(),
      getPendingInvitations: serviceLocator<GetPendingInvitationsUseCase>(),
      getFamilyTransactions: serviceLocator<GetFamilyTransactionsUseCase>(),
      allocateFunds: serviceLocator<AllocateFundsUseCase>(),
      generateMemberCard: serviceLocator<GenerateMemberCardUseCase>(),
      freezeFamilyAccount: serviceLocator<FreezeFamilyAccountUseCase>(),
      unfreezeFamilyAccount: serviceLocator<UnfreezeFamilyAccountUseCase>(),
      deleteFamilyAccount: serviceLocator<DeleteFamilyAccountUseCase>(),
      leaveFamilyAccount: serviceLocator<LeaveFamilyAccountUseCase>(),
      processMemberContribution:
          serviceLocator<ProcessMemberContributionUseCase>(),
      setupFamilyAccount: serviceLocator<SetupFamilyAccountUseCase>(),
      updateFundDistributionMode:
          serviceLocator<UpdateFundDistributionModeUseCase>(),
      updateFamilySettings: serviceLocator<UpdateFamilySettingsUseCase>(),
      getMyInvitationHistory: serviceLocator<GetMyInvitationHistoryUseCase>(),
      getSentInvitations: serviceLocator<GetSentInvitationsUseCase>(),
    ),
  );

  // ================== Feature: General Chat ==================
  // Uses Enhanced Chat Gateway with LLM-based intent classification
  // Gateway provides: intent classification, conversation memory, service switching

  // Data Sources
  serviceLocator.registerLazySingleton<GeneralChatDataSource>(
    () => HttpGeneralChatDataSource(
      dio: serviceLocator<Dio>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      baseUrl: dotenv.env['CHAT_GATEWAY_URL'] ??
          endpointRegistry.httpChatAgent, // Enhanced Gateway
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<GeneralChatRepository>(
    () => GeneralChatRepositoryImpl(
      dataSource: serviceLocator<GeneralChatDataSource>(),
    ),
  );

  // Use Cases
  serviceLocator.registerLazySingleton<SendGeneralChatMessageUseCase>(
    () => SendGeneralChatMessageUseCaseImpl(
      repository: serviceLocator<GeneralChatRepository>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => GeneralChatCubit(
        sendMessageUseCase: serviceLocator<SendGeneralChatMessageUseCase>(),
        loadHistoryUseCase:
            serviceLocator<LoadMicroserviceChatHistoryUseCase>(),
        authCubit: serviceLocator<AuthenticationCubit>(),
        // Multi-tab session manager — wires session-switching to history reload.
        sessionManager: serviceLocator<ChatSessionManager>(),
      ));

  // Screens
  serviceLocator.registerFactory(() => GeneralChatScreen());

  // ================== Feature: Microservice Chat (Per-Service Bottom Sheet) ==================

  // ChatSessionManager is registered in the AI Chat section above (shared dependency)

  // Data Sources — Python Chat Agent Gateway (existing, for central chatbot)
  serviceLocator.registerLazySingleton<MicroserviceChatDataSource>(
    () => HttpMicroserviceChatDataSource(
      dio: Dio(BaseOptions(
        connectTimeout: const Duration(seconds: 30),
        receiveTimeout: const Duration(
            seconds: 75), // Agent may take 55s (tool calls + OpenAI retries)
        sendTimeout: const Duration(seconds: 30),
      )),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      baseUrl: dotenv.env['CHAT_GATEWAY_URL'] ?? endpointRegistry.httpChatAgent,
    ),
  );

  // gRPC Channel — Chat Proxy Gateway (port 50074)
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createChatProxyChannel(),
    instanceName: 'chatProxyChannel',
  );

  // gRPC Client — DirectChatService
  serviceLocator
      .registerLazySingleton<direct_chat_grpc.DirectChatServiceClient>(
    () => direct_chat_grpc.DirectChatServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'chatProxyChannel'),
    ),
  );

  // Data Sources — Go Chat Proxy Gateway gRPC (replaces HTTP)
  serviceLocator.registerLazySingleton<GrpcDirectChatDataSource>(
    () => GrpcDirectChatDataSource(
      client: serviceLocator<direct_chat_grpc.DirectChatServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<MicroserviceChatRepository>(
    () => MicroserviceChatRepositoryImpl(
      dataSource: serviceLocator<MicroserviceChatDataSource>(),
      directDataSource: serviceLocator<GrpcDirectChatDataSource>(),
    ),
  );

  // Use Cases — Standard (Python gateway path)
  serviceLocator.registerLazySingleton<SendMicroserviceChatMessageUseCase>(
    () => SendMicroserviceChatMessageUseCase(
      repository: serviceLocator<MicroserviceChatRepository>(),
    ),
  );
  serviceLocator.registerLazySingleton<LoadMicroserviceChatHistoryUseCase>(
    () => LoadMicroserviceChatHistoryUseCase(
      repository: serviceLocator<MicroserviceChatRepository>(),
    ),
  );

  // Use Cases — Direct (Go Chat Proxy Gateway path)
  serviceLocator.registerLazySingleton<SendDirectChatMessageUseCase>(
    () => SendDirectChatMessageUseCase(
      repository: serviceLocator<MicroserviceChatRepository>(),
    ),
  );
  serviceLocator.registerLazySingleton<LoadDirectChatHistoryUseCase>(
    () => LoadDirectChatHistoryUseCase(
      repository: serviceLocator<MicroserviceChatRepository>(),
    ),
  );

  // ================== Feature: Transaction History ==================

  // gRPC Client - Connects to Accounts Service on Core Gateway
  // Uses the Core Gateway channel for authenticated calls
  serviceLocator.registerLazySingleton<AccountsGrpcClient>(
    () => AccountsGrpcClient(
      client: serviceLocator<accounts_grpc.AccountsServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Virtual Account Repository and Use Case
  serviceLocator.registerLazySingleton<IVirtualAccountRepository>(
    () => VirtualAccountRepositoryImpl(
      grpcClient: serviceLocator<AccountsGrpcClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );
  serviceLocator.registerLazySingleton<CreateVirtualAccountUseCase>(
    () => CreateVirtualAccountUseCase(
        serviceLocator<IVirtualAccountRepository>()),
  );
  // Proactive VA provisioning (dashboard-on-land + deposit fallback).
  serviceLocator.registerLazySingleton<VaProvisioningService>(
    () => VaProvisioningService(
      serviceLocator<CreateVirtualAccountUseCase>(),
      serviceLocator<SecureStorageService>(),
      ProveKycHttpService(serviceLocator<SecureStorageService>()),
    ),
  );

  // Cache Data Source - SQLite for offline support
  serviceLocator.registerLazySingleton<TransactionHistoryCacheDataSource>(
    () => TransactionHistoryCacheDataSource(),
  );

  // Repository - gRPC-based implementation with local caching
  // Uses AccountsGrpcClient to communicate with accounts microservice
  serviceLocator.registerLazySingleton<TransactionHistoryRepository>(
    () => TransactionHistoryRepositoryGrpc(
      grpcClient: serviceLocator<AccountsGrpcClient>(),
      accountManager: serviceLocator<AccountManager>(),
      localeManager: serviceLocator<LocaleManager>(),
      storage: serviceLocator<FlutterSecureStorage>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => TransactionHistoryCubit(
        repository: serviceLocator<TransactionHistoryRepository>(),
      ));

  serviceLocator.registerFactory(() => RecipientTransactionHistoryCubit(
        repository: serviceLocator<TransactionHistoryRepository>(),
        paymentsDataSource: serviceLocator<IPaymentsTransferDataSource>(),
        accountManager: serviceLocator<AccountManager>(),
      ));

  // Screens
  serviceLocator.registerFactory(() => DashboardTransactionHistoryScreen());
  serviceLocator.registerFactoryParam<ServiceTransactionHistoryScreen,
      TransactionServiceType, void>(
    (serviceType, _) =>
        ServiceTransactionHistoryScreen(serviceType: serviceType),
  );

  // ================== Network Optimization: Cache & Offline Queue ==================
  // These services enable offline-first patterns for low-network regions

  // SWR Cache Manager - Stale-While-Revalidate caching for list data
  serviceLocator.registerLazySingleton<SWRCacheManager>(() => SWRCacheManager(
        storage: serviceLocator<FlutterSecureStorage>(),
      ));

  // Mutation Queue - Queues failed operations for retry when online
  serviceLocator.registerLazySingleton<MutationQueue>(() => MutationQueue(
        storage: serviceLocator<FlutterSecureStorage>(),
      ));

  // Mutation Executor - Processes queued mutations using registered handlers
  serviceLocator.registerLazySingleton<MutationExecutor>(() {
    final executor = MutationExecutor(
      mutationQueue: serviceLocator<MutationQueue>(),
    );

    // Register TagPay mutation handlers (creation only - payments are NOT queued offline)
    executor.registerHandler(
      MutationType.tagCreation,
      (mutation) async {
        final repository = serviceLocator<TagPayRepository>();
        await repository.createTag(
          taggedUserTagPay: mutation.payload['taggedUserTagPay'] as String,
          amount: (mutation.payload['amount'] as num).toDouble(),
          currency: mutation.payload['currency'] as String,
          description: mutation.payload['description'] as String?,
        );
      },
    );

    // Register invoice creation mutation handler (creation only - payments are NOT queued offline)
    executor.registerHandler(
      MutationType.invoiceCreation,
      (mutation) async {
        final repository = serviceLocator<InvoiceRepository>();
        // Reconstruct items from payload
        final itemsJson = mutation.payload['items'] as List;
        final items = itemsJson
            .map((item) => InvoiceItem.fromJson(item as Map<String, dynamic>))
            .toList();

        final typeStr = mutation.payload['type'] as String;
        final type = InvoiceType.values.firstWhere(
          (e) => e.name == typeStr,
          orElse: () => InvoiceType.invoice,
        );

        final invoice = Invoice(
          id: '',
          title: mutation.payload['title'] as String,
          description: mutation.payload['description'] as String,
          items: items,
          type: type,
          currency: mutation.payload['currency'] as String,
          amount: (mutation.payload['totalAmount'] as num).toDouble(),
          totalAmount: (mutation.payload['totalAmount'] as num).toDouble(),
          status: (mutation.payload['sendImmediately'] as bool?) == true
              ? InvoiceStatus.pending
              : InvoiceStatus.draft,
          createdAt: DateTime.now(),
          dueDate: mutation.payload['dueDate'] != null
              ? DateTime.parse(mutation.payload['dueDate'] as String)
              : null,
          taxAmount: (mutation.payload['taxAmount'] as num?)?.toDouble(),
          discountAmount:
              (mutation.payload['discountAmount'] as num?)?.toDouble(),
          notes: mutation.payload['notes'] as String?,
          toEmail: mutation.payload['toEmail'] as String?,
          toName: mutation.payload['toName'] as String?,
          fromUserId: '', // Will be set from auth token
        );
        await repository.createInvoice(invoice);
      },
    );

    // NOTE: Payment mutation handlers (tagPayment, transfer, invoicePayment, groupContribution)
    // are intentionally NOT registered. Financial operations should NEVER be queued offline
    // due to security risks (stale balances, expired tokens, regulatory concerns).

    return executor;
  });

  // ================== Feature: Payroll (Business) ==================
  // Uses dedicated Business Gateway (gRPC:50079, HTTP:8085)

  // Business Gateway gRPC Channel
  serviceLocator.registerLazySingleton<ClientChannel>(
    () => GrpcChannelFactory.createBusinessChannel(),
    instanceName: 'businessChannel',
  );

  // PayrollServiceClient - via Business Gateway
  serviceLocator.registerLazySingleton<payroll_pb.PayrollServiceClient>(
    () => payroll_pb.PayrollServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'businessChannel'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<PayrollRepository>(
    () => PayrollRepositoryGrpcImpl(
      client: serviceLocator<payroll_pb.PayrollServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => PayrollCubit(
        repository: serviceLocator<PayrollRepository>(),
      ));

  // ================== Feature: Inventory (Business) ==================

  // InventoryServiceClient - via Business Gateway (shared connection)
  serviceLocator.registerLazySingleton<payroll_pb.InventoryServiceClient>(
    () => payroll_pb.InventoryServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'businessChannel'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<InventoryRepository>(
    () => InventoryRepositoryGrpcImpl(
      client: serviceLocator<payroll_pb.InventoryServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => InventoryCubit(
        repository: serviceLocator<InventoryRepository>(),
      ));

  // ================== Feature: Customer CRM (Business) ==================

  // CustomerServiceClient - via Business Gateway (shared connection)
  serviceLocator.registerLazySingleton<payroll_pb.CustomerServiceClient>(
    () => payroll_pb.CustomerServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'businessChannel'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<CustomerRepository>(
    () => CustomerRepositoryGrpcImpl(
      client: serviceLocator<payroll_pb.CustomerServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => CustomerCubit(
        repository: serviceLocator<CustomerRepository>(),
      ));

  // ================== Feature: Expenses (Business — Phase 5) ==================

  // ExpenseServiceClient - via Business Gateway (shared connection)
  serviceLocator.registerLazySingleton<payroll_pb.ExpenseServiceClient>(
    () => payroll_pb.ExpenseServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'businessChannel'),
    ),
  );

  // Repository
  serviceLocator.registerLazySingleton<ExpenseRepository>(
    () => ExpenseRepositoryGrpcImpl(
      client: serviceLocator<payroll_pb.ExpenseServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Cubit
  serviceLocator.registerFactory(() => ExpenseCubit(
        repository: serviceLocator<ExpenseRepository>(),
      ));

  // ================== Feature: Tax Management (Business) ==================

  // TaxServiceClient - via Business Gateway (shared connection)
  serviceLocator.registerLazySingleton<payroll_pb.TaxServiceClient>(
    () => payroll_pb.TaxServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'businessChannel'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<TaxRepository>(
    () => TaxRepositoryGrpcImpl(
      client: serviceLocator<payroll_pb.TaxServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => TaxCubit(
        repository: serviceLocator<TaxRepository>(),
      ));

  // ================== Feature: Inventory Enhanced (Business) ==================

  // InventoryEnhancedServiceClient - via Business Gateway (shared connection)
  serviceLocator
      .registerLazySingleton<payroll_pb.InventoryEnhancedServiceClient>(
    () => payroll_pb.InventoryEnhancedServiceClient(
      serviceLocator<ClientChannel>(instanceName: 'businessChannel'),
    ),
  );

  // Repositories
  serviceLocator.registerLazySingleton<InventoryEnhancedRepository>(
    () => InventoryEnhancedRepositoryGrpcImpl(
      client: serviceLocator<payroll_pb.InventoryEnhancedServiceClient>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Blocs/Cubits
  serviceLocator.registerFactory(() => InventoryEnhancedCubit(
        repository: serviceLocator<InventoryEnhancedRepository>(),
      ));

  // ================== Feature: Business Analytics ==================

  serviceLocator.registerFactory(() => BusinessAnalyticsCubit(
        accountsClient: serviceLocator<accounts_grpc.AccountsServiceClient>(),
        callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      ));

  // ================== Feature: Account Actions ==================
  // Manages card/account actions: freeze/unfreeze, security settings, limits, documents

  // Repository
  serviceLocator.registerLazySingleton<IAccountActionsRepository>(
    () => AccountActionsRepositoryImpl(
      accountClient: serviceLocator<account_grpc.AccountServiceClient>(),
      accountsClient: serviceLocator<accounts_grpc.AccountsServiceClient>(),
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );

  // Cubit - Factory for fresh instances per account
  serviceLocator.registerFactory<AccountActionsCubit>(
    () => AccountActionsCubit(
      serviceLocator<IAccountActionsRepository>(),
    ),
  );

  // ================== Feature: Plan My Day ==================
  // Day planning, task management, and productivity tracking

  // Repository (lazy singleton — shared HTTP client)
  serviceLocator.registerLazySingleton<IPlanMyDayRepository>(
    () => PlanMyDayRepository(
      // Plan My Day rides the SAME gateway as LazerSpray (lifestyle-gateway);
      // the standalone planning-gateway was removed. Falls back to the lifestyle
      // REST base which the tunnel routes and which does real JWKS auth.
      baseUrl:
          dotenv.env['LIFESTYLE_GATEWAY_URL'] ?? endpointRegistry.httpLifestyle,
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      accountManager: serviceLocator<AccountManager>(),
      // Active dashboard region — planning-service scopes Plan My Day by locale.
      localeManager: serviceLocator<LocaleManager>(),
      // Use the SHARED secure storage (AndroidOptions encryptedSharedPreferences:
      // true) the auth flow writes the token to. A default FlutterSecureStorage()
      // reads a different Android backend → "No authentication token found".
      storage: serviceLocator<FlutterSecureStorage>(),
    ),
  );

  // Calendar Sync Service (lazy singleton — shared calendar sync state)
  serviceLocator.registerLazySingleton<CalendarSyncService>(
    () => CalendarSyncService(
      // Plan My Day rides the SAME gateway as LazerSpray (lifestyle-gateway);
      // the standalone planning-gateway was removed. Falls back to the lifestyle
      // REST base which the tunnel routes and which does real JWKS auth.
      baseUrl:
          dotenv.env['LIFESTYLE_GATEWAY_URL'] ?? endpointRegistry.httpLifestyle,
      accountManager: serviceLocator<AccountManager>(),
      localeManager: serviceLocator<LocaleManager>(),
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      storage: serviceLocator<FlutterSecureStorage>(), // shared encrypted store
    ),
  );

  // Cubit (factory — fresh instance per screen navigation). Also reads CRM
  // contacts (read-only) so task cards can show a linked-person chip.
  serviceLocator.registerFactory<PlanMyDayCubit>(
    () => PlanMyDayCubit(
      serviceLocator<IPlanMyDayRepository>(),
      serviceLocator<ContactRepository>(),
    ),
  );

  // ── Gmail / email integration inside Plan My Day ──────────────────────
  // Rides the SAME lifestyle-gateway base + shared encrypted secure storage as
  // Plan My Day. See EmailRepository (mirrors PlanMyDayRepository).
  serviceLocator.registerLazySingleton<EmailRepository>(
    () => EmailRepository(
      baseUrl:
          dotenv.env['LIFESTYLE_GATEWAY_URL'] ?? endpointRegistry.httpLifestyle,
      callOptionsHelper: serviceLocator<GrpcCallOptionsHelper>(),
      accountManager: serviceLocator<AccountManager>(),
      storage: serviceLocator<FlutterSecureStorage>(),
    ),
  );

  // Realtime WS consumer (factory — one per cubit; disposed with the cubit).
  serviceLocator.registerFactory<EmailWebSocketService>(
    () =>
        EmailWebSocketService(storage: serviceLocator<FlutterSecureStorage>()),
  );

  // Cubit (factory — fresh instance per email flow navigation)
  serviceLocator.registerFactory<EmailCubit>(
    () => EmailCubit(
      serviceLocator<EmailRepository>(),
      serviceLocator<EmailWebSocketService>(),
    ),
  );

  // ── CRM contacts inside Plan My Day (People view) ─────────────────────
  serviceLocator.registerLazySingleton<ContactRepository>(
    () => ContactRepository(
      baseUrl:
          dotenv.env['LIFESTYLE_GATEWAY_URL'] ?? endpointRegistry.httpLifestyle,
      accountManager: serviceLocator<AccountManager>(),
      localeManager: serviceLocator<LocaleManager>(),
      storage: serviceLocator<FlutterSecureStorage>(),
    ),
  );
  serviceLocator.registerFactory<ContactCubit>(
    () => ContactCubit(serviceLocator<ContactRepository>()),
  );

  // ── Notes & Habits inside Plan My Day ─────────────────────────────────
  serviceLocator.registerLazySingleton<NoteRepository>(
    () => NoteRepository(
      baseUrl:
          dotenv.env['LIFESTYLE_GATEWAY_URL'] ?? endpointRegistry.httpLifestyle,
      accountManager: serviceLocator<AccountManager>(),
      localeManager: serviceLocator<LocaleManager>(),
      storage: serviceLocator<FlutterSecureStorage>(),
    ),
  );
  serviceLocator.registerFactory<NoteCubit>(
    () => NoteCubit(serviceLocator<NoteRepository>()),
  );
  serviceLocator.registerLazySingleton<HabitRepository>(
    () => HabitRepository(
      baseUrl:
          dotenv.env['LIFESTYLE_GATEWAY_URL'] ?? endpointRegistry.httpLifestyle,
      accountManager: serviceLocator<AccountManager>(),
      localeManager: serviceLocator<LocaleManager>(),
      storage: serviceLocator<FlutterSecureStorage>(),
    ),
  );
  serviceLocator.registerFactory<HabitCubit>(
    () => HabitCubit(serviceLocator<HabitRepository>()),
  );

  // ================== Feature: SprayMe ==================
  // TikTok-style money spraying for celebrations

  // WebSocket Service (singleton — shared connection)
  serviceLocator.registerLazySingleton<SprayMeWebSocketService>(
    () => SprayMeWebSocketService(),
  );

  // Data Source (HTTP via Dio to lifestyle-gateway, reuses lifestyle gateway URL)
  serviceLocator.registerLazySingleton<SprayMeRemoteDataSource>(
    () {
      // The SprayMeRemoteDataSource paths already carry the `/api/v1` prefix
      // (`/api/v1/sprayme/...`). Both LIFESTYLE_GATEWAY_URL and
      // endpointRegistry.httpLifestyle ALSO end in `/api/v1`, so Dio would
      // concatenate to `.../api/v1/api/v1/sprayme/...` → 404 (wallet won't
      // load, gifting/sessions/livestream all fail). Strip a trailing `/api/v1`
      // (+ slashes) so the final URL has exactly one — same fix as
      // PlanMyDayRepository._normalizeBase.
      final spraymeBase = (dotenv.env['LIFESTYLE_GATEWAY_URL'] ??
              endpointRegistry.httpLifestyle)
          .replaceAll(RegExp(r'/+$'), '')
          .replaceAll(RegExp(r'/api/v1$'), '');
      final dio = Dio(BaseOptions(
        baseUrl: spraymeBase,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
      ));

      final authInterceptor = DioAuthInterceptor(
        storage: serviceLocator<FlutterSecureStorage>(),
        dio: dio,
        localeManager: serviceLocator<LocaleManager>(),
        accountManager: serviceLocator<AccountManager>(),
      );

      final grpcHelper = serviceLocator<GrpcCallOptionsHelper>();
      authInterceptor.onTokenRefreshNeeded = grpcHelper.onTokenRefreshNeeded;

      dio.interceptors.add(authInterceptor);

      // Forward the logged-in user's display name so the backend records who
      // hosted/joined/sprayed (the JWT carries no name; the gateway forwards
      // the X-User-Name header into x-user-name metadata). Without this, host
      // names, participant names and gift-banner sender names render blank.
      final secureStorage = serviceLocator<SecureStorageService>();
      dio.interceptors.add(InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final fullName = await secureStorage.getUserFullName();
            if (fullName != null && fullName.isNotEmpty) {
              options.headers['X-User-Name'] = fullName;
            }
          } catch (_) {
            // Best-effort — never block the request on a name lookup.
          }
          handler.next(options);
        },
      ));

      return SprayMeRemoteDataSource(dio);
    },
  );

  // Repository
  serviceLocator.registerLazySingleton<ISprayMeRepository>(
    () => SprayMeRepositoryImpl(serviceLocator<SprayMeRemoteDataSource>()),
  );

  // Cubit
  serviceLocator.registerFactory<SprayMeCubit>(
    () => SprayMeCubit(serviceLocator<ISprayMeRepository>()),
  );

  // Chat Service (singleton — connects to chat-agent-gateway for AI responses)
  serviceLocator.registerLazySingleton<SprayMeChatService>(
    () => SprayMeChatService(
      storage: serviceLocator<SecureStorageService>(),
    ),
  );

  // LazerAI (voice agent summon + on-device wake-word) for spray lives
  serviceLocator.registerLazySingleton<SprayLazerAiService>(
    () => SprayLazerAiService(
      storage: serviceLocator<SecureStorageService>(),
    ),
  );

  // Room Cubit (factory — fresh per spray room)
  serviceLocator.registerFactory<SprayRoomCubit>(
    () => SprayRoomCubit(
      repository: serviceLocator<ISprayMeRepository>(),
      wsService: serviceLocator<SprayMeWebSocketService>(),
    ),
  );

  // Live-video Cubit (factory — fresh per spray room; shares the WS singleton)
  serviceLocator.registerFactory<SprayLiveCubit>(
    () => SprayLiveCubit(
      repository: serviceLocator<ISprayMeRepository>(),
      wsService: serviceLocator<SprayMeWebSocketService>(),
    ),
  );

  // ================== Feature: Move Money ==================

  // Data Source (gRPC, uses existing BankingServiceClient)
  serviceLocator.registerLazySingleton<MoveMoneyGrpcDataSource>(
    () => MoveMoneyGrpcDataSource(
      serviceLocator<banking_grpc.BankingServiceClient>(),
      serviceLocator<GrpcCallOptionsHelper>(),
    ),
  );

  // Cubit (factory — fresh instance per screen)
  serviceLocator.registerFactory<MoveMoneyCubit>(
    () => MoveMoneyCubit(serviceLocator<MoveMoneyGrpcDataSource>()),
  );

  // Mandate Cubit (lazy singleton — shared mandate state across screens)
  serviceLocator.registerLazySingleton<MandateCubit>(
    () => MandateCubit(serviceLocator<OpenBankingGrpcDataSource>()),
  );

  // ================== Feature: P2P Chat ==================

  // WebSocket Service (singleton — shared connection)
  serviceLocator.registerLazySingleton<P2PChatWebSocketService>(
    () => P2PChatWebSocketService(),
  );

  // Data Source
  serviceLocator.registerLazySingleton<P2PChatRemoteDatasource>(
    () => P2PChatRemoteDatasource(),
  );

  // Repository
  serviceLocator.registerLazySingleton<P2PChatRepository>(
    () => P2PChatRepositoryImpl(
      remoteDatasource: serviceLocator<P2PChatRemoteDatasource>(),
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );

  // Cubits
  serviceLocator.registerFactory<P2PChatCubit>(
    () => P2PChatCubit(
      repository: serviceLocator<P2PChatRepository>(),
      wsService: serviceLocator<P2PChatWebSocketService>(),
      secureStorage: serviceLocator<SecureStorageService>(),
      accountsClient: serviceLocator<AccountsGrpcClient>(),
      accountManager: serviceLocator<AccountManager>(),
      localeManager: serviceLocator<LocaleManager>(),
      currentUserId: '', // Set at runtime via cubit
    ),
  );

  serviceLocator.registerLazySingleton<P2PConversationsCubit>(
    () => P2PConversationsCubit(
      repository: serviceLocator<P2PChatRepository>(),
      wsService: serviceLocator<P2PChatWebSocketService>(),
      secureStorage: serviceLocator<SecureStorageService>(),
    ),
  );

  print("Dependency Injection Initialized with Hierarchical Order");

  // Fire-and-forget: refresh the platform-supported-locales list from
  // the backend so CountryLocales.all reflects what the platform
  // currently supports rather than the static fallback. The fetch is
  // unauthenticated (public RPC on accounts-service) so it succeeds
  // before login. Failures are silent — fallback list keeps working.
  unawaited(_refreshSupportedLocalesFromBackend());
}

Future<void> _refreshSupportedLocalesFromBackend() async {
  final manager = serviceLocator<LocaleManager>();
  final repo = serviceLocator<IMultiCountryRepository>();
  await manager.refreshSupportedLocales(() async {
    final res = await repo.getSupportedLocales();
    return res.fold(
      (_) => const [],
      (locales) => locales
          .map((l) => (
                locale: l.locale,
                countryCode: l.countryCode,
                countryName: l.countryName,
                currencyCode: l.currencyCode,
                flagEmoji: l.flagEmoji,
                isActive: l.isActive,
              ))
          .toList(),
    );
  });
}
