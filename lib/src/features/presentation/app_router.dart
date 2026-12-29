import 'package:lazervault/src/features/uplift/presentation/views/uplift_detail_screen.dart';
import 'package:lazervault/src/features/vendor_campaigns/presentation/cubit/vendor_campaign_cubit.dart';
import 'package:lazervault/src/features/ticketing/presentation/cubit/ticketing_cubit.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/events_screen.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/event_detail_screen.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/my_tickets_screen.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/my_events_screen.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/create_event_screen.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/organiser_event_screen.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/check_in_screen.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/event_attendees_screen.dart';
import 'package:lazervault/src/features/ticketing/presentation/screens/edit_event_screen.dart';
import 'package:lazervault/src/generated/ticketing.pb.dart' as tk;
import 'package:lazervault/src/features/vendor_campaigns/presentation/views/vendor_campaigns_screen.dart';
import 'package:lazervault/src/features/support/presentation/support_desk_screen.dart';
import 'package:lazervault/src/features/uplift/presentation/views/uplift_home_screen.dart';
import 'package:flutter/material.dart';
import 'package:lazervault/src/features/impersonation/presentation/impersonation_search_screen.dart';
import 'package:lazervault/src/features/contactless_payment/services/contactless_websocket_service.dart';
import 'package:flutter_bloc/flutter_bloc.dart' hide Transition;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get/get.dart';
import 'package:lazervault/core/utilities/safe_args.dart';
import 'package:lazervault/core/config/feature_flags.dart';
import 'package:lazervault/core/types/app_routes.dart';
import 'package:lazervault/core/types/transaction.dart';
import 'package:lazervault/src/features/authentication/domain/entities/user.dart';
import 'package:lazervault/src/features/send_funds/presentation/chatbot_transfer_screen.dart';
import 'package:lazervault/src/features/funds/cubit/transfer_cubit.dart';
import 'package:lazervault/src/features/authentication/presentation/views/email_sign_in_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/email_verification_screen.dart';
import 'package:lazervault/src/features/authentication/cubit/email_verification_cubit.dart';
import 'package:lazervault/src/features/identity/cubit/identity_cubit.dart';
import 'package:lazervault/src/features/authentication/presentation/views/phone_verification_screen.dart';
import 'package:lazervault/src/features/authentication/cubit/phone_verification_cubit.dart';
import 'package:lazervault/src/features/authentication/presentation/views/passcode_setup_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/passcode_flow_screen.dart';
import 'package:lazervault/src/features/transaction_pin/presentation/views/transaction_pin_setup_screen.dart';
import 'package:lazervault/src/features/transaction_pin/presentation/views/pin_management_screen.dart';
import 'package:lazervault/src/features/transaction_pin/presentation/views/forgot_pin_screen.dart';
import 'package:lazervault/src/features/crypto/presentation/view/crypto_screen.dart';
import 'package:lazervault/src/features/crypto/presentation/view/buy_crypto_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/send_funds/transfer_receipt_screen.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/gift_cards_screen.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/gift_card_from_reference_screen.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/purchase_gift_card_screen.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/gift_card_details_screen.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/gift_card_purchase_processing_screen.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/gift_card_sell_processing_screen.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/my_gift_cards_screen.dart';
import 'package:lazervault/src/features/gift_cards/domain/entities/gift_card_entity.dart';
import 'package:lazervault/src/features/gift_cards/cubit/gift_card_cubit.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/sell_gift_card_screen.dart';
import 'package:lazervault/src/features/gift_cards/presentation/view/my_sales_screen.dart';
import 'package:lazervault/src/features/presentation/views/onboarding_carousel_screen.dart';
import 'package:lazervault/src/features/presentation/views/cb_currency_exchange/cb_currency_exchange_screen.dart';
import 'package:lazervault/src/features/presentation/views/cb_currency_exchange/currency_deposit_screen.dart';
import 'package:lazervault/src/features/presentation/views/deposit/deposit_method_selection_screen.dart';
import 'package:lazervault/src/features/presentation/views/deposit/deposit_amount_screen.dart';
import 'package:lazervault/src/features/presentation/views/deposit/deposit_review_screen.dart';
import 'package:lazervault/src/features/presentation/views/deposit/deposit_success_screen.dart';
import 'package:lazervault/src/features/presentation/views/create_new_password_screen.dart';
import 'package:lazervault/src/features/presentation/views/enable_biometric_access_screen.dart';
import 'package:lazervault/src/features/presentation/views/face_scan_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/facial_login_screen.dart';
import 'package:lazervault/src/features/presentation/views/facial_biometric_verification_screen.dart';
import 'package:lazervault/src/features/presentation/views/flights/flights_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/deposit_funds_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/withdraw_funds_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/send_funds/initiate_send_funds_screen.dart';
import 'package:lazervault/src/features/presentation/views/languages_screen.dart';
import 'package:lazervault/src/features/presentation/views/my_account_screen.dart';
import 'package:lazervault/src/features/presentation/views/password_recovery_screen.dart';
import 'package:lazervault/src/features/settings/presentation/view/settings_screen.dart';
import 'package:lazervault/src/features/presentation/views/verify_password_reset_otp_screen.dart';
import 'package:lazervault/src/features/presentation/views/camera_scan_screen.dart';
import 'package:lazervault/src/features/presentation/views/dashboard/dashboard_screen.dart';
import 'package:lazervault/src/features/presentation/views/input_pin_screen.dart';
import 'package:lazervault/src/features/presentation/views/new_card_screen.dart';
import 'package:lazervault/src/features/presentation/views/review_funds_transfer_screen.dart';
import 'package:lazervault/src/features/presentation/views/select_country_screen.dart';
import 'package:lazervault/src/features/recipients/data/models/recipient_model.dart';
import 'package:lazervault/src/features/recipients/presentation/view/add_recipient_screen.dart';
import 'package:lazervault/src/features/recipients/presentation/view/select_recipient_screen.dart';
import 'package:lazervault/src/features/recipients/presentation/view/qr_scanner_screen.dart';
import 'package:lazervault/src/features/recipients/presentation/view/my_qr_code_screen.dart';
import 'package:lazervault/src/features/split_bills/presentation/cubit/split_bill_cubit.dart';
import 'package:lazervault/src/features/plan_my_day/email/presentation/cubit/email_cubit.dart';
import 'package:lazervault/src/features/plan_my_day/email/presentation/screens/email_inbox_screen.dart';
import 'package:lazervault/src/features/plan_my_day/email/presentation/screens/email_thread_screen.dart';
import 'package:lazervault/src/features/plan_my_day/email/presentation/screens/email_drafts_screen.dart';
import 'package:lazervault/src/features/plan_my_day/email/presentation/screens/email_settings_screen.dart';
import 'package:lazervault/src/features/split_bills/presentation/view/split_bill_home_screen.dart';
import 'package:lazervault/src/features/split_bills/presentation/view/create_split_bill_screen.dart';
import 'package:lazervault/src/features/split_bills/presentation/view/split_bill_detail_screen.dart';
import 'package:lazervault/src/features/split_bills/presentation/view/pay_split_bill_screen.dart';
import 'package:lazervault/src/features/split_bills/presentation/view/split_bill_receipt_screen.dart';
import 'package:lazervault/src/features/presentation/views/send_fund_receipt_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/send_funds/transfer_processing_screen.dart';
import 'package:lazervault/src/features/presentation/views/set_fingerprint_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/passcode_sign_in_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/sign_up_screen.dart';
import 'package:lazervault/src/features/authentication/cubit/phone_passcode_cubit.dart';
import 'package:lazervault/src/features/authentication/presentation/views/phone_entry_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/phone_otp_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/phone_passcode_create_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/phone_passcode_login_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/forgot_passcode_phone_screen.dart';
import 'package:lazervault/src/features/authentication/cubit/passcode_reset_cubit.dart';
import 'package:lazervault/src/features/authentication/presentation/views/phone_personal_details_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/phone_email_verification_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/two_factor_verification_screen.dart';
import 'package:lazervault/src/features/authentication/presentation/views/two_factor_settings_screen.dart';
import 'package:lazervault/src/features/investments/presentation/view/invest_activity_screen.dart';
import 'package:lazervault/src/features/investments/presentation/view/invest_asset_hub_screen.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_details_screen.dart';
import 'package:lazervault/src/features/stocks/presentation/navigation/stock_details_route_args.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_trade_flow_screen.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_trade_payment_screen.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_trade_review_screen.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_trade_receipt_screen.dart';
import 'package:lazervault/src/features/stocks/cubit/stock_cubit.dart';
import 'package:lazervault/src/features/stocks/domain/entities/stock_entity.dart';
import 'package:lazervault/src/features/presentation/views/upload_image_scren.dart';
import 'package:lazervault/src/features/portfolio/presentation/view/portfolio_details_screen.dart';
import 'package:lazervault/src/features/portfolio/presentation/cubit/portfolio_cubit.dart';
import '../../../core/services/injection_container.dart';
import 'package:lazervault/core/services/locale_manager.dart';
import 'package:lazervault/src/features/funds/cubit/withdrawal_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/deposit_cubit.dart';
import 'package:lazervault/src/features/recipients/presentation/cubit/recipient_cubit.dart';
import 'package:lazervault/src/features/stocks/presentation/view/stock_chart_details_screen.dart';
import '../investments/presentation/view/investments_screen.dart';
import 'package:lazervault/src/features/crypto/cubit/crypto_cubit.dart';
import 'package:lazervault/src/features/rmb/cubit/rmb_cubit.dart';
import 'package:lazervault/src/features/rmb/presentation/view/rmb_landing_screen.dart';
import 'package:lazervault/src/features/rmb/presentation/view/rmb_receipt_screen.dart';
import 'package:lazervault/src/features/rmb/presentation/view/rmb_history_screen.dart';
import 'package:lazervault/src/features/crypto/presentation/view/crypto_detail_screen.dart';
import 'package:lazervault/src/features/crypto/domain/entities/crypto_entity.dart';
import 'package:lazervault/src/features/crypto/presentation/view/crypto_chart_details_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_home_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_list_screen.dart';
import 'package:lazervault/src/features/cards/presentation/cubit/card_cubit.dart';
import 'package:lazervault/src/features/cards/presentation/view/card_creation_form_screen.dart';
import 'package:lazervault/src/features/cards/presentation/view/card_creation_receipt_screen.dart';
import 'package:lazervault/src/features/voice_enrollment/cubit/voice_enrollment_cubit.dart';
import 'package:lazervault/src/features/voice_enrollment/presentation/voice_enrollment_carousel_screen.dart';
import 'package:lazervault/src/features/voice/screens/voice_settings_screen.dart';
import 'package:lazervault/src/features/voice/screens/voice_cloning_screen.dart';
import 'package:lazervault/src/features/voice/cubit/voice_settings_cubit.dart';
import 'package:lazervault/src/features/voice_activation/presentation/voice_activation_prompt_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/cubit/invoice_cubit.dart';
import 'package:lazervault/src/features/invoice/presentation/view/create_invoice_carousel.dart';
import 'package:lazervault/src/features/invoice/presentation/cubit/create_invoice_cubit.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_details_screen.dart';
import 'package:lazervault/src/features/invoice/domain/entities/invoice_entity.dart';
import 'package:lazervault/src/features/invoice/presentation/view/incoming_tagged_invoices_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/view/outgoing_tagged_invoices_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/cubit/tagged_invoice_cubit.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_preview_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_payment_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_processing_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_item_payment_screen.dart';
import 'package:lazervault/src/features/invoice/presentation/view/invoice_payment_receipt_screen.dart';
// AI Scan to Pay imports
import 'package:lazervault/src/features/ai_scan_to_pay/presentation/view/ai_scan_to_pay_screen.dart';
import 'package:lazervault/src/features/ai_scan_to_pay/presentation/cubit/ai_scan_cubit.dart';
import 'package:lazervault/src/features/ai_scan_to_pay/presentation/view/ai_scan_camera_screen.dart';
import 'package:lazervault/src/features/ai_scan_to_pay/presentation/view/ai_scan_confirm_screen.dart';
import 'package:lazervault/src/features/ai_scan_to_pay/presentation/view/ai_scan_receipt_screen.dart';
import 'package:lazervault/src/features/ai_scan_to_pay/domain/entities/scan_entities.dart'
    as scan_entities;
// import 'package:lazervault/src/features/ai_scan_to_pay/presentation/view/ai_scan_payment_screen.dart';
// import 'package:lazervault/src/features/ai_scan_to_pay/presentation/view/ai_scan_payment_success_screen.dart';
// import 'package:lazervault/src/features/ai_scan_to_pay/domain/entities/scan_entities.dart';

// Move Money imports
import 'package:lazervault/src/features/move_money/cubit/move_money_cubit.dart';
import 'package:lazervault/src/features/move_money/cubit/mandate_cubit.dart';
import 'package:lazervault/src/features/move_money/presentation/screens/move_transfer_flow_screen.dart';
import 'package:lazervault/src/features/move_money/presentation/screens/move_money_dashboard_screen.dart';
import 'package:lazervault/src/features/move_money/presentation/screens/move_history_screen.dart';
import 'package:lazervault/src/features/move_money/presentation/screens/move_transfer_receipt_screen.dart';
import 'package:lazervault/src/features/move_money/presentation/screens/move_transfer_detail_screen.dart';
import 'package:lazervault/src/features/move_money/cubit/wallet_transfer_cubit.dart';
import 'package:lazervault/src/features/move_money/presentation/screens/wallet_transfer_flow_screen.dart';
import 'package:lazervault/src/features/move_money/presentation/screens/wallet_transfer_receipt_screen.dart';
import 'package:lazervault/src/features/move_money/presentation/screens/wallet_history_screen.dart';
import 'package:lazervault/src/features/open_banking/cubit/open_banking_cubit.dart';

// Group Account imports
import 'package:lazervault/src/features/group_account/presentation/cubit/group_account_cubit.dart';
import 'package:lazervault/src/features/group_account/presentation/views/group_account_list_screen.dart';
import 'package:lazervault/src/features/group_account/presentation/views/group_details_screen.dart';
import 'package:lazervault/src/features/group_account/presentation/views/group_join_link_screen.dart';
import 'package:lazervault/src/features/group_account/presentation/views/contribution_details_screen.dart';
import 'package:lazervault/src/features/group_account/presentation/views/make_payment_screen.dart';
import 'package:lazervault/src/features/group_account/presentation/views/public_groups_screen.dart';
import 'package:lazervault/src/features/group_account/presentation/views/group_leaderboard_screen.dart';
import 'package:lazervault/src/features/group_account/domain/entities/group_entities.dart';

// Insurance imports
import 'package:lazervault/src/features/insurance/presentation/cubit/insurance_cubit.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_list_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_policy_detail_view.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_payment_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_payment_confirmation_screen.dart';
import 'package:lazervault/src/features/insurance/domain/entities/insurance_entity.dart';
import 'package:lazervault/src/features/insurance/domain/entities/insurance_payment_entity.dart';
import 'package:lazervault/src/features/insurance/domain/entities/insurance_claim_entity.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_guide_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_faq_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_contact_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_documents_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_claim_tracking_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_how_it_works_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/file_credit_life_claim_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/insurance_all_policies_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/my_claims_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/purchase_history_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/view/purchase_detail_user_screen.dart';
import 'package:lazervault/src/features/insurance/presentation/cubit/my_claims_cubit.dart';
import 'package:lazervault/src/features/insurance/presentation/cubit/purchase_history_cubit.dart';

// ePIN (Recharge card printing) imports
import 'package:lazervault/src/features/epin/presentation/cubit/epin_cubit.dart';
import 'package:lazervault/src/features/epin/presentation/view/epin_home_screen.dart';
import 'package:lazervault/src/features/epin/presentation/view/epin_processing_screen.dart';
import 'package:lazervault/src/features/epin/presentation/view/epin_receipt_screen.dart';
import 'package:lazervault/src/features/epin/presentation/view/epin_orders_screen.dart';
// Betting (Fund betting account) imports
import 'package:lazervault/src/features/betting/presentation/cubit/betting_cubit.dart';
import 'package:lazervault/src/features/betting/presentation/view/betting_home_screen.dart';
import 'package:lazervault/src/features/betting/presentation/view/betting_review_screen.dart';
import 'package:lazervault/src/features/betting/presentation/view/betting_processing_screen.dart';
import 'package:lazervault/src/features/betting/presentation/view/betting_receipt_screen.dart';
import 'package:lazervault/src/features/betting/presentation/view/betting_history_screen.dart';
import 'package:lazervault/src/features/betting/presentation/view/betting_beneficiaries_screen.dart';
// Bulk SMS imports
import 'package:lazervault/src/features/bulk_sms/presentation/cubit/bulk_sms_cubit.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/view/bulk_sms_screen.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/view/buy_credits_screen.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/view/compose_campaign_screen.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/view/campaign_review_screen.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/view/campaign_processing_screen.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/view/campaign_receipt_screen.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/view/campaigns_screen.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/view/campaign_detail_screen.dart';
import 'package:lazervault/src/features/bulk_sms/presentation/view/sender_ids_screen.dart';
// Airtime imports
import 'package:lazervault/src/features/airtime/presentation/cubit/airtime_cubit.dart';
import 'package:lazervault/src/features/airtime/presentation/cubit/intl_airtime_cubit.dart';
import 'package:lazervault/src/features/airtime/presentation/view/airtime_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/intl_country_selection_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/intl_airtime_purchase_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/intl_review_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/intl_receipt_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/airtime_payment_confirmation_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/airtime_history_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/airtime_details_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/airtime_beneficiaries_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/airtime_auto_recharge_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/airtime_reminders_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/create_airtime_reminder_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/airtime_transfer_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/view/airtime_transfer_review_screen.dart';
import 'package:lazervault/src/features/airtime/presentation/cubit/airtime_reminder_cubit.dart';
import 'package:lazervault/src/features/airtime_to_cash/presentation/cubit/airtime_to_cash_cubit.dart';
import 'package:lazervault/src/features/airtime_to_cash/presentation/view/airtime_to_cash_provider_select_screen.dart';
import 'package:lazervault/src/features/airtime_to_cash/presentation/view/vtuafrica_airtime_to_cash_screen.dart';
import 'package:lazervault/src/features/airtime_to_cash/presentation/view/vtuafrica_transfer_screen.dart';
import 'package:lazervault/src/features/airtime_to_cash/presentation/view/automation_airtime_to_cash_screen.dart';
import 'package:lazervault/src/features/airtime_to_cash/presentation/view/airtime_to_cash_pending_screen.dart';
import 'package:lazervault/src/features/airtime_to_cash/presentation/view/a2c_processing_screen.dart';
import 'package:lazervault/src/features/airtime_to_cash/presentation/view/a2c_result_screen.dart';

// AutoSave imports
import 'package:lazervault/src/features/autosave/presentation/cubit/autosave_cubit.dart';
import 'package:lazervault/src/features/autosave/presentation/views/autosave_dashboard_screen.dart';
import 'package:lazervault/src/features/autosave/presentation/views/create_autosave_rule_screen.dart';
import 'package:lazervault/src/features/autosave/presentation/views/edit_autosave_rule_screen.dart';
import 'package:lazervault/src/features/autosave/presentation/views/autosave_rule_review_screen.dart';
import 'package:lazervault/src/features/autosave/presentation/views/autosave_rule_processing_screen.dart';
import 'package:lazervault/src/features/autosave/presentation/views/autosave_rule_receipt_screen.dart';
import 'package:lazervault/src/features/autosave/presentation/views/autosave_rule_details_screen.dart';
import 'package:lazervault/src/features/autosave/presentation/views/autosave_rules_list_screen.dart';
import 'package:lazervault/src/features/autosave/presentation/views/autosave_transactions_screen.dart';

// Batch Transfer imports
import 'package:lazervault/src/features/funds/cubit/batch_transfer_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/saved_batches_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/saved_batch_detail_cubit.dart';
import 'package:lazervault/src/features/funds/cubit/batch_receipt_cubit.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/batch_transfer_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/batch_transfer_review_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/batch_transfer_processing_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/batch_transfer_receipt_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/batch_transfer_history_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/batch_transfer_detail_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/saved_batches_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/saved_batch_detail_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/batch_receipt_detailed_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/batch_transfer/batch_item_receipt_screen.dart';
import 'package:lazervault/src/features/funds/cubit/recurring_transfer_cubit.dart';
import 'package:lazervault/src/features/funds/presentation/view/recurring_transfers/recurring_transfers_list_screen.dart';
import 'package:lazervault/src/features/funds/presentation/view/recurring_transfers/recurring_transfer_detail_screen.dart';

// Statistics imports
import 'package:lazervault/src/features/statistics/cubit/statistics_cubit.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/spending_detail_screen.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/monthly_trends_detail_screen.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/category_analysis_detail_screen.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/comparison_detail_screen.dart';

// Budget imports
import 'package:lazervault/src/features/statistics/cubit/budget_cubit.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/budget_list_screen.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/create_budget_screen.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/budget_detail_screen.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/budget_ai_insights_screen.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/budget_reminders_screen.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/financial_goals_screen.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/recurring_bills_screen.dart';
import 'package:lazervault/src/features/statistics/cubit/category_management_cubit.dart';
import 'package:lazervault/src/features/statistics/presentation/screens/category_management_screen.dart';

// Credit Score & Open Banking imports
import 'package:lazervault/src/features/open_banking/presentation/screens/credit_score_screen.dart';
import 'package:lazervault/src/features/open_banking/presentation/screens/linked_accounts_screen.dart'
    as open_banking;
import 'package:lazervault/src/features/open_banking/presentation/screens/link_bank_screen.dart'
    as open_banking;

// Tag Pay imports
import 'package:lazervault/src/features/tag_pay/presentation/cubit/tag_pay_cubit.dart';
import 'package:lazervault/src/features/tag_pay/presentation/view/tag_pay_home_screen.dart';
import 'package:lazervault/src/features/tag_pay/presentation/view/create_tag_screen_redesigned.dart';
import 'package:lazervault/src/features/tag_pay/presentation/view/tag_amount_screen.dart';
import 'package:lazervault/src/features/tag_pay/presentation/view/tag_payment_confirmation_screen.dart';
import 'package:lazervault/src/features/tag_pay/presentation/view/tag_payment_receipt_screen.dart';
import 'package:lazervault/src/features/tag_pay/presentation/view/tag_creation_processing_screen.dart';
import 'package:lazervault/src/features/tag_pay/presentation/view/tag_creation_receipt_screen.dart';
import 'package:lazervault/src/features/tag_pay/domain/entities/user_tag_entity.dart';
import 'package:lazervault/src/features/escrow/presentation/cubit/escrow_cubit.dart';
import 'package:lazervault/src/features/escrow/presentation/view/escrow_home_screen.dart';
import 'package:lazervault/src/features/escrow/presentation/view/create_escrow_deal_screen.dart';
import 'package:lazervault/src/features/escrow/presentation/view/escrow_deal_detail_screen.dart';
import 'package:lazervault/src/features/escrow/presentation/view/escrow_receipt_screen.dart';
import 'package:lazervault/src/features/escrow/presentation/view/escrow_invoice_screen.dart';
import 'package:lazervault/src/features/escrow/presentation/view/escrow_offer_view_screen.dart';
import 'package:lazervault/src/features/escrow/presentation/view/create_escrow_offer_screen.dart';
import 'package:lazervault/src/features/escrow/presentation/view/escrow_offers_list_screen.dart';
import 'package:lazervault/src/features/account_cards_summary/cubit/account_cards_summary_cubit.dart';

// QR Pay imports
import 'package:lazervault/src/features/qr_payment/presentation/cubit/qr_payment_cubit.dart';
import 'package:lazervault/src/features/qr_payment/presentation/view/qr_pay_home_screen.dart';
import 'package:lazervault/src/features/qr_payment/presentation/view/generate_qr_screen.dart';
import 'package:lazervault/src/features/qr_payment/presentation/view/qr_display_screen.dart';
import 'package:lazervault/src/features/qr_payment/presentation/view/scan_qr_screen.dart';
import 'package:lazervault/src/features/qr_payment/presentation/view/qr_payment_confirmation_screen.dart';
import 'package:lazervault/src/features/qr_payment/presentation/view/qr_payment_processing_screen.dart';
import 'package:lazervault/src/features/qr_payment/presentation/view/qr_payment_receipt_screen.dart';
import 'package:lazervault/src/features/qr_payment/presentation/view/generated_qr_history_screen.dart';
import 'package:lazervault/src/features/qr_payment/presentation/view/qr_payments_history_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/cubit/id_pay_cubit.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/id_pay_home_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/create_id_pay_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/id_pay_created_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/id_pay_lookup_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/id_pay_payment_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/id_pay_receipt_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/id_pay_details_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/id_pay_organization_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/create_organization_screen.dart';
import 'package:lazervault/src/features/id_pay/presentation/view/id_pay_organization_details_screen.dart';

// Contactless Payment imports
import 'package:lazervault/src/features/contactless_payment/presentation/cubit/contactless_payment_cubit.dart';
import 'package:lazervault/src/features/contactless_payment/presentation/view/contactless_payment_home_screen.dart';
import 'package:lazervault/src/features/card_acceptance/presentation/view/card_acceptance_screen.dart';
import 'package:lazervault/src/features/contactless_payment/presentation/view/create_payment_session_screen.dart';
import 'package:lazervault/src/features/contactless_payment/presentation/view/nfc_reader_screen.dart';
import 'package:lazervault/src/features/contactless_payment/presentation/view/payment_history_screen.dart'
    as contactless_history;
import 'package:lazervault/src/features/contactless_payment/domain/repositories/contactless_payment_repository.dart';

// Crowdfund imports
import 'package:lazervault/src/features/crowdfund/presentation/cubit/crowdfund_cubit.dart';
import 'package:lazervault/src/features/sprayme/presentation/cubit/sprayme_cubit.dart';
import 'package:lazervault/src/features/sprayme/presentation/screens/join_session_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/crowdfund_home_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/crowdfund_list_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/crowdfund_details_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/create_crowdfund_carousel.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/donation_payment_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/donation_processing_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/donation_receipt_screen.dart';
import 'package:lazervault/src/features/crowdfund/domain/entities/crowdfund_entities.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/crowdfund_leaderboard_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/my_campaigns_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/crowdfund_statistics_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/my_donations_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/cubit/leaderboard_cubit.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/notification_channels_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/crowdfund_report_screen.dart';
import 'package:lazervault/src/features/crowdfund/presentation/views/crowdfund_appeal_screen.dart';
import 'package:lazervault/src/features/crowdfund/data/datasources/crowdfund_grpc_data_source.dart';

// Electricity Bill imports
import 'package:lazervault/src/features/electricity_bill/presentation/cubit/electricity_bill_cubit.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/cubit/beneficiary_cubit.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/cubit/auto_recharge_cubit.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/cubit/reminder_cubit.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/view/electricity_bill_home_screen.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/view/meter_input_screen.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/view/payment_confirmation_screen.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/view/payment_processing_screen.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/view/payment_receipt_screen.dart'
    as bill_receipt;
import 'package:lazervault/src/features/electricity_bill/presentation/view/payment_history_screen.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/view/beneficiaries_screen.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/view/auto_recharge_list_screen.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/view/reminders_screen.dart';
import 'package:lazervault/src/features/electricity_bill/presentation/view/create_reminder_screen.dart';

// Bills Hub import
import 'package:lazervault/src/features/bills/presentation/view/bills_hub_screen.dart';

// Cable TV imports
import 'package:lazervault/src/features/cable_tv/presentation/cubit/cable_tv_cubit.dart';
import 'package:lazervault/src/features/cable_tv/presentation/cubit/cable_tv_beneficiary_cubit.dart';
import 'package:lazervault/src/features/cable_tv/presentation/cubit/cable_tv_auto_recharge_cubit.dart';
import 'package:lazervault/src/features/cable_tv/presentation/cubit/cable_tv_reminder_cubit.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/cable_tv_home_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/cable_tv_beneficiaries_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/cable_tv_auto_recharge_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/create_cable_tv_auto_recharge_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/cable_tv_reminders_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/create_cable_tv_reminder_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/cable_tv_history_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/smart_card_input_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/package_selection_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/cable_tv_payment_confirmation_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/cable_tv_payment_processing_screen.dart';
import 'package:lazervault/src/features/cable_tv/presentation/view/cable_tv_payment_receipt_screen.dart';

// Education imports
import 'package:lazervault/src/features/education/presentation/cubit/education_cubit.dart';
import 'package:lazervault/src/features/education/presentation/cubit/education_history_cubit.dart';
import 'package:lazervault/src/features/education/presentation/view/education_home_screen.dart';
import 'package:lazervault/src/features/education/presentation/view/education_purchase_screen.dart';
import 'package:lazervault/src/features/education/presentation/view/education_payment_confirmation_screen.dart';
import 'package:lazervault/src/features/education/presentation/view/education_payment_processing_screen.dart';
import 'package:lazervault/src/features/education/presentation/view/education_pin_result_screen.dart';
import 'package:lazervault/src/features/education/presentation/view/education_history_screen.dart';
import 'package:lazervault/src/features/education/presentation/view/education_pin_details_screen.dart';
import 'package:lazervault/src/features/education/presentation/view/education_saved_candidates_screen.dart';
import 'package:lazervault/src/features/education/presentation/view/education_reminders_screen.dart';
import 'package:lazervault/src/features/education/presentation/view/create_education_reminder_screen.dart';
import 'package:lazervault/src/features/education/presentation/cubit/education_beneficiary_cubit.dart';
import 'package:lazervault/src/features/education/presentation/cubit/education_reminder_cubit.dart';
import 'package:lazervault/src/features/education/domain/repositories/education_repository.dart';

// Water Bill imports
import 'package:lazervault/src/features/water_bill/presentation/cubit/water_bill_cubit.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/water_bill_home_screen_new.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/water_bill_customer_input_screen_new.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/water_bill_payment_confirmation_screen_new.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/water_bill_payment_processing_screen.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/water_bill_payment_receipt_screen.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/water_bill_history_screen.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/water_saved_accounts_screen.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/water_auto_recharge_screen.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/create_water_auto_recharge_screen.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/water_reminders_screen.dart';
import 'package:lazervault/src/features/water_bill/presentation/view/create_water_reminder_screen.dart';
import 'package:lazervault/src/features/water_bill/presentation/cubit/water_auto_recharge_cubit.dart';
import 'package:lazervault/src/features/water_bill/presentation/cubit/water_beneficiary_cubit.dart';
import 'package:lazervault/src/features/water_bill/presentation/cubit/water_reminder_cubit.dart';

// Internet Bill imports
import 'package:lazervault/src/features/internet_bill/presentation/cubit/internet_bill_cubit.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_bill_home_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_account_input_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_package_selection_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_payment_confirmation_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_payment_processing_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_payment_receipt_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_saved_beneficiaries_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_rollover_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/create_internet_rollover_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_reminders_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/create_internet_reminder_screen.dart';
import 'package:lazervault/src/features/internet_bill/presentation/cubit/internet_reminder_cubit.dart';
import 'package:lazervault/src/features/internet_bill/presentation/cubit/internet_beneficiary_cubit.dart';
import 'package:lazervault/src/features/internet_bill/presentation/cubit/internet_auto_recharge_cubit.dart';
import 'package:lazervault/src/features/internet_bill/presentation/view/internet_history_screen.dart';

// Data Bundles imports
import 'package:lazervault/src/features/data_bundles/presentation/cubit/data_bundles_cubit.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_bundles_home_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/intl_data_purchase_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/intl_data_checkout_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/intl_data_processing_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/intl_data_receipt_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/intl_data_beneficiaries_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/intl_data_auto_recharge_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/intl_data_reminders_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/intl_data_cubit.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_bundles_history_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_beneficiaries_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_auto_recharge_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/create_data_auto_recharge_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_reminders_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/create_data_reminder_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/data_beneficiary_cubit.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/data_auto_recharge_cubit.dart';
import 'package:lazervault/src/features/data_bundles/presentation/cubit/data_reminder_cubit.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_plan_selection_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_recipient_input_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_payment_confirmation_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_payment_processing_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/data_payment_receipt_screen.dart';
import 'package:lazervault/src/features/data_bundles/presentation/view/auto_renew_management_screen.dart';

// Subscription Tracker imports
import 'package:lazervault/src/features/subscriptions/presentation/screens/subscription_dashboard_screen.dart';
import 'package:lazervault/src/features/subscriptions/presentation/screens/subscription_detail_screen.dart';

// Currency Exchange imports (BLoC/Cubit)
import 'package:lazervault/src/features/currency_exchange/presentation/cubit/exchange_cubit.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/cubit/exchange_prediction_cubit.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/views/exchange_home_screen.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/views/exchange_processing_screen.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/views/exchange_recipient_screen.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/views/exchange_receipt_screen.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/views/exchange_receipt_by_ref_screen.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/views/exchange_detail_screen.dart';
import 'package:lazervault/src/features/currency_exchange/presentation/views/exchange_history_screen.dart';

// Settings imports
import 'package:lazervault/src/features/referral/presentation/screens/referral_dashboard_screen.dart';
import 'package:lazervault/src/features/referral/presentation/screens/all_referrals_screen.dart';
import 'package:lazervault/src/features/referral/presentation/screens/lazer_points_screen.dart';
import 'package:lazervault/src/features/referral/presentation/cubit/referral_cubit.dart';

// WhatsApp Banking imports
import 'package:lazervault/src/features/whatsapp_banking/cubit/whatsapp_banking_cubit.dart';
import 'package:lazervault/src/features/whatsapp_banking/presentation/screens/whatsapp_main_screen.dart';
import 'package:lazervault/src/features/whatsapp_banking/presentation/screens/whatsapp_linking_screen.dart';
import 'package:lazervault/src/features/whatsapp_banking/presentation/screens/whatsapp_security_screen.dart';

// Channel Management imports
import 'package:lazervault/src/features/channel_management/cubit/channel_management_cubit.dart';
import 'package:lazervault/src/features/channel_management/presentation/screens/channel_management_screen.dart';
import 'package:lazervault/src/features/channel_management/presentation/screens/channel_activation_screen.dart';
import 'package:lazervault/src/features/channel_management/presentation/screens/channel_pin_setup_screen.dart';

// KYC imports
import 'package:lazervault/src/features/kyc/presentation/views/bvn_verification_screen.dart';
import 'package:lazervault/src/features/kyc/presentation/views/bvn_signup_screen.dart';
// Payroll imports (Business)
import 'package:lazervault/src/features/payroll/presentation/cubit/payroll_cubit.dart';
import 'package:lazervault/src/features/payroll/presentation/views/payroll_home_screen.dart';
import 'package:lazervault/src/features/payroll/presentation/views/employee_list_screen.dart';
import 'package:lazervault/src/features/payroll/presentation/views/add_employee_screen.dart';
import 'package:lazervault/src/features/payroll/presentation/views/pay_run_list_screen.dart';
import 'package:lazervault/src/features/payroll/presentation/views/create_pay_run_screen.dart';
import 'package:lazervault/src/features/payroll/presentation/views/pay_run_details_screen.dart';
import 'package:lazervault/src/features/payroll/presentation/views/pay_slip_details_screen.dart';
import 'package:lazervault/src/features/payroll/presentation/views/pay_run_receipt_screen.dart';

// Inventory Imports (Business)
import 'package:lazervault/src/features/inventory/presentation/cubit/inventory_cubit.dart';
import 'package:lazervault/src/features/inventory/presentation/views/inventory_list_screen.dart';
import 'package:lazervault/src/features/inventory/presentation/views/add_inventory_item_screen.dart';
import 'package:lazervault/src/features/inventory/presentation/views/inventory_item_details_screen.dart';
import 'package:lazervault/src/features/inventory/presentation/views/edit_inventory_item_screen.dart';
import 'package:lazervault/src/features/inventory/domain/entities/inventory_item_entity.dart';

// Customer CRM Imports (Business)
import 'package:lazervault/src/features/customers/presentation/cubit/customer_cubit.dart';
import 'package:lazervault/src/features/customers/presentation/views/customer_list_screen.dart';
import 'package:lazervault/src/features/customers/presentation/views/add_customer_screen.dart';
import 'package:lazervault/src/features/customers/presentation/views/customer_details_screen.dart';
import 'package:lazervault/src/features/customers/presentation/views/edit_customer_screen.dart';
import 'package:lazervault/src/features/expenses/domain/entities/expense_entity.dart';
import 'package:lazervault/src/features/expenses/presentation/cubit/expense_cubit.dart';
import 'package:lazervault/src/features/expenses/presentation/views/expenses_list_screen.dart';
import 'package:lazervault/src/features/expenses/presentation/views/add_expense_screen.dart';
import 'package:lazervault/src/features/expenses/presentation/views/expense_details_screen.dart';
import 'package:lazervault/src/features/customers/domain/entities/customer_entity.dart';

// Inventory Enhanced Imports (Business)
import 'package:lazervault/src/features/inventory/presentation/cubit/inventory_enhanced_cubit.dart';
import 'package:lazervault/src/features/inventory/presentation/views/supplier_list_screen.dart';
import 'package:lazervault/src/features/inventory/presentation/views/purchase_order_list_screen.dart';
import 'package:lazervault/src/features/inventory/presentation/views/inventory_valuation_screen.dart';
import 'package:lazervault/src/features/inventory/presentation/views/expiry_alerts_screen.dart';

// Tax Management Imports (Business)
import 'package:lazervault/src/features/tax/presentation/cubit/tax_cubit.dart';
import 'package:lazervault/src/features/tax/presentation/views/tax_dashboard_screen.dart';
import 'package:lazervault/src/features/tax/presentation/views/tax_calendar_screen.dart';
import 'package:lazervault/src/features/tax/presentation/views/tax_obligations_screen.dart';
import 'package:lazervault/src/features/tax/presentation/views/tax_documents_screen.dart';
import 'package:lazervault/src/features/tax/presentation/views/vat_schedule_screen.dart';
import 'package:lazervault/src/features/tax/presentation/views/record_vat_screen.dart';
import 'package:lazervault/src/features/tax/presentation/views/wht_schedule_screen.dart';
import 'package:lazervault/src/features/tax/presentation/views/record_wht_screen.dart';

// Business Dashboard
import 'package:lazervault/src/features/business_analytics/presentation/cubit/business_analytics_cubit.dart';
import 'package:lazervault/src/features/business_analytics/presentation/views/analytics_screen.dart';
import 'package:lazervault/src/features/business/presentation/view/business_dashboard_screen.dart';
import 'package:lazervault/src/features/business/presentation/view/record_sale_screen.dart';
import 'package:lazervault/src/features/business/presentation/view/sales_list_screen.dart';

import 'package:lazervault/src/features/presentation/views/debug_settings_screen.dart';
import 'package:lazervault/core/services/secure_storage_service.dart';
import 'package:lazervault/src/features/p2p_chat/presentation/pages/financial_connections_screen.dart';
import 'package:lazervault/src/features/p2p_chat/presentation/pages/p2p_chat_page.dart';
import 'package:lazervault/src/features/p2p_chat/presentation/cubit/p2p_conversations_cubit.dart';
import 'package:lazervault/src/features/p2p_chat/presentation/cubit/p2p_chat_cubit.dart';
import 'package:lazervault/src/features/p2p_chat/services/p2p_chat_websocket_service.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_cubit.dart';
import 'package:lazervault/src/features/authentication/cubit/authentication_state.dart';
import 'package:lazervault/src/core/grpc/accounts_grpc_client.dart';
import 'package:lazervault/core/services/account_manager.dart';

// Social Linking imports
import 'package:lazervault/src/features/social_linking/presentation/screens/linked_accounts_screen.dart';
import 'package:lazervault/src/features/social_linking/presentation/cubit/social_linking_cubit.dart';

// Lock Funds imports
import 'package:lazervault/src/features/lock_funds/presentation/cubit/lock_funds_cubit.dart';
import 'package:lazervault/src/features/lock_funds/presentation/screens/lock_funds_list_screen.dart';
import 'package:lazervault/src/features/lock_funds/presentation/screens/lock_fund_receipt_screen.dart';
import 'package:lazervault/src/features/lock_funds/presentation/screens/lock_fund_details_by_id_screen.dart';

// Family Account imports
import 'package:lazervault/src/features/family_account/presentation/cubit/family_account_cubit.dart';
import 'package:lazervault/src/features/family_account/domain/entities/family_account_entities.dart';
import 'package:lazervault/src/features/family_account/presentation/views/create_family_account_carousel.dart';
import 'package:lazervault/src/features/family_account/presentation/views/family_activation_setup_screen.dart';
import 'package:lazervault/src/features/family_account/presentation/views/family_add_member_screen.dart';
import 'package:lazervault/src/features/family_account/presentation/views/family_invite_member_flow_screen.dart';
import 'package:lazervault/src/features/family_account/presentation/views/family_account_detail_screen.dart';
import 'package:lazervault/src/features/family_account/presentation/views/family_edit_member_limits_screen.dart';
import 'package:lazervault/src/features/family_account/presentation/views/family_accounts_list_screen.dart';
import 'package:lazervault/src/features/family_account/presentation/views/family_archived_accounts_screen.dart';
import 'package:lazervault/src/features/family_account/presentation/views/family_pending_invitations_screen.dart';
import 'package:lazervault/src/features/family_account/presentation/views/family_sent_invitations_screen.dart';

// Transaction History imports (Redesigned)
import 'package:lazervault/core/types/unified_transaction.dart';
import 'package:lazervault/src/features/transaction_history/presentation/cubit/transaction_history_cubit.dart';
import 'package:lazervault/src/features/transaction_history/presentation/screens/dashboard_transaction_history_screen.dart';
import 'package:lazervault/src/features/transaction_history/presentation/screens/service_transaction_history_screen.dart';
import 'package:lazervault/src/features/transaction_history/presentation/screens/transaction_deep_link_screen.dart';
import 'package:lazervault/src/features/transaction_history/presentation/screens/statement_export_screen.dart';
import 'package:lazervault/core/shared_widgets/lazer_vault_loader.dart';
import '../gift_cards/presentation/view/gift_card_sale_receipt_screen.dart';
// Notification destinations — see the GetPages at the end of this list.
import 'package:lazervault/src/features/admin_alerts/admin_alerts_screen.dart';
import 'package:lazervault/src/features/plan_my_day/presentation/cubit/plan_my_day_cubit.dart';
import 'package:lazervault/src/features/plan_my_day/presentation/screens/reminder_management_screen.dart';
import 'package:lazervault/src/features/presentation/views/notification_screen.dart';
import '../fcy_account/presentation/fcy_kyc_wizard_screen.dart';
import '../fcy_account/presentation/cubit/fcy_kyc_cubit.dart';
import 'package:lazervault/core/shared_widgets/feature_gate_guard.dart';
import 'package:lazervault/core/shared_widgets/locale_gate_guard.dart';
import 'package:lazervault/core/shared_widgets/platform_service_guard.dart';
import 'package:lazervault/src/features/support/presentation/support_tickets_screen.dart';

class AppRouter {
  // Phone+passcode SIGNUP is a multi-screen journey whose working state
  // (chosen passcode in particular) lives in-memory on the cubit and is NOT
  // persisted. The flow therefore needs ONE shared cubit instance across its
  // screens — a per-route factory instance would lose the passcode between
  // pages. The cubit is registered as a factory (per the DI contract); we
  // resolve a single instance here, reset on entry, and reuse via
  // BlocProvider.value on the subsequent signup screens. Login is independent
  // and uses its own fresh instance.
  static PhonePasscodeCubit? _phoneSignupCubit;
  static PhonePasscodeCubit _phoneSignup({bool reset = false}) {
    if (reset || _phoneSignupCubit == null) {
      _phoneSignupCubit = serviceLocator<PhonePasscodeCubit>();
    }
    return _phoneSignupCubit!;
  }

  static final routes = [
    // The intro onboarding carousel was removed; `_determineInitialRoute` never
    // resolves to '/' anymore. This entry stays only so GetX has a valid default
    // route — it points at the email sign-in screen and is not reached in normal
    // navigation (fresh users go straight to phone signup / email sign-in).
    GetPage(
      name: AppRoutes.root,
      page: () => serviceLocator<EmailSignInScreen>(),
      transition: Transition.fade,
    ),
    // Admin-only read-only "view as user" directory. Registered like any other
    // page: the gate is the role check at the entry point plus the server's
    // own 403, never route obscurity.
    GetPage(
      name: AppRoutes.impersonationSearch,
      page: () => const ImpersonationSearchScreen(),
      transition: Transition.rightToLeft,
    ),
    // First-launch intro carousel (shown once per install by
    // _determineInitialRoute, before the auth entry). Self-contained: on
    // finish/skip it sets has_seen_onboarding and routes to phone/email entry.
    GetPage(
      name: AppRoutes.onboarding,
      page: () => const OnboardingCarouselScreen(),
      transition: Transition.fadeIn,
    ),
    // Foreign-currency (USD/GBP/EUR) account activation — the Fincra FCY KYC +
    // document flow, as a multi-step wizard that prefills what we already hold.
    //
    // The cubit is provided HERE, ABOVE the screen, not inside its build(). A
    // provider created in the screen's own build makes State.context an ancestor
    // of the provider, so context.read from the screen — or from any modal sheet
    // it opens, which renders in a separate overlay route — throws
    // ProviderNotFound. That failure is silent inside an onPressed callback: the
    // button simply does nothing, which is exactly how goal creation broke.
    GetPage(
      name: AppRoutes.fcyActivation,
      page: () {
        final args = Get.arguments;
        final currency = (args is Map ? (args['currency'] as String?) : null)
            ?.trim()
            .toUpperCase();
        return BlocProvider(
          create: (_) => FcyKycCubit(currency: currency ?? 'USD'),
          child: const FcyKycWizardScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // ── Phone + Passcode auth flow ──────────────────────────────────────
    GetPage(
      name: AppRoutes.phoneEntry,
      // New journey — reset the shared signup cubit.
      page: () => BlocProvider.value(
        value: _phoneSignup(reset: true),
        child: const PhoneEntryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.phoneOtp,
      page: () => BlocProvider.value(
        value: _phoneSignup(),
        child: const PhoneOtpScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.phonePasscodeCreate,
      page: () => BlocProvider.value(
        value: _phoneSignup(),
        child: const PhonePasscodeCreateScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.phonePersonalDetails,
      page: () => BlocProvider.value(
        value: _phoneSignup(),
        child: const PhonePersonalDetailsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.phoneEmailVerification,
      page: () => BlocProvider.value(
        value: _phoneSignup(),
        child: const PhoneEmailVerificationScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // "Switch User": phone+passcode login for a different user. Fresh cubit so
    // the switch is a clean login; on success it updates the stored user cache.
    GetPage(
      name: AppRoutes.phonePasscodeLogin,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PhonePasscodeCubit>(),
        child: const PhonePasscodeLoginScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // "Forgot your passcode?" (phone+passcode): phone-OTP passcode reset.
    GetPage(
      name: AppRoutes.forgotPasscodePhone,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PasscodeResetCubit>(),
        child: const ForgotPasscodePhoneScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // No splash route — main() resolves the boot destination before
    // runApp(), so the GetMaterialApp boots straight onto the real route
    // while the native Android splash stays visible underneath. There is
    // no Flutter SplashScreen widget anymore.
    GetPage(
      name: AppRoutes.dashboard,
      page: () => serviceLocator<DashboardScreen>(),
      // NO TRANSITION on purpose. Almost every route into the dashboard is an
      // `offAllNamed`, which removes the routes underneath immediately — so a
      // sliding transition animates the dashboard over an EMPTY navigator and
      // the app canvas shows through as a black screen for the whole
      // animation. It was most obvious after a Face ID unlock, where the OS
      // sheet closes and the next thing you see is black. A fade has the same
      // problem (black shows through the fade); only skipping the animation
      // removes the gap.
      transition: Transition.noTransition,
    ),
    GetPage(
      name: AppRoutes.newCard,
      page: () => serviceLocator<NewCardScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cameraScan,
      page: () => serviceLocator<CameraScanScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.uploadImage,
      page: () => serviceLocator<UploadImageScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.flights,
      page: () => serviceLocator<FlightsScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.crypto,
      // PLATFORM GUARD: on iOS, crypto is hidden from non-whitelisted users
      // (Apple's crypto rules). Wrapping the route — not just the tile —
      // closes every door into it at once (push, deep link, AI chip, the
      // hold resolver, the Pay-with-Crypto buy CTA) and never builds the
      // CryptoCubit when hidden. Redirects silently rather than naming crypto.
      page: () => PlatformServiceGuard(
        visible: () => FeatureFlags.cryptoVisibleOnPlatform(),
        builder: (context) => BlocProvider(
          create: (context) => serviceLocator<CryptoCubit>(),
          child: serviceLocator<CryptoScreen>(),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    // ── RMB (Chinese Yuan cross-border payout) ──────────────────────────
    GetPage(
      name: AppRoutes.rmb,
      page: () => BlocProvider(
        create: (_) => serviceLocator<RmbCubit>(),
        child: const RmbLandingScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.rmbReceipt,
      page: () {
        final args = (Get.arguments as Map?) ?? const {};
        return RmbReceiptScreen(
          transferId: args['transferId'] as String? ?? '',
          fromHistory: args['fromHistory'] as bool? ?? false,
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.rmbHistory,
      page: () => const RmbHistoryScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cryptoDetails,
      page: () {
        final crypto = Get.arguments as Crypto;
        return BlocProvider(
          create: (context) => serviceLocator<CryptoCubit>(),
          child: serviceLocator<CryptoDetailScreen>(param1: crypto),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.buyCrypto,
      page: () {
        final selectedCrypto = Get.arguments as Crypto?;
        return BlocProvider(
          create: (context) => serviceLocator<CryptoCubit>(),
          child: BuyCryptoScreen(selectedCrypto: selectedCrypto),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stocks,
      page: () => BlocProvider(
        create: (context) => serviceLocator<StockCubit>(),
        child: const InvestAssetHubScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.investments,
      page: () => serviceLocator<InvestmentsScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.portfolioDetails,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PortfolioCubit>()..loadPortfolio(),
        child: const PortfolioDetailsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.giftCards,
      page: () => BlocProvider(
        create: (_) => serviceLocator<GiftCardCubit>(),
        child: serviceLocator<GiftCardsScreen>(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.selectRecipient,
      // TransferCubit provided too so the short flow (admin-gated, requested via
      // arguments:{'shortFlow':true}) can run amount → PIN → send on this same
      // screen. Harmless for the long flow. Other cubits the inline AddRecipient
      // needs (AccountVerification, ContactSync, Profile, AccountCardsSummary,
      // Authentication) are global providers from main.dart.
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<RecipientCubit>()),
          BlocProvider(create: (_) => serviceLocator<TransferCubit>()),
        ],
        child: serviceLocator<SelectRecipientScreen>(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Transparent quick-send host for the short-flow autoContinue case (chat/QR/
    // repeat). Same screen + cubits as selectRecipient, but opaque:false +
    // noTransition so the amount sheet presents directly over the caller with no
    // opaque intermediate screen flashing on open or close.
    GetPage(
      name: AppRoutes.quickSend,
      opaque: false,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<RecipientCubit>()),
          BlocProvider(create: (_) => serviceLocator<TransferCubit>()),
        ],
        child: serviceLocator<SelectRecipientScreen>(),
      ),
      transition: Transition.noTransition,
    ),
    GetPage(
      name: AppRoutes.addRecipient,
      page: () => BlocProvider(
        create: (_) => serviceLocator<RecipientCubit>(),
        child: serviceLocator<AddRecipientScreen>(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.qrScanner,
      page: () => const QRScannerScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.myQRCode,
      // Provide a QRPaymentCubit so the screen can subscribe to the realtime
      // WS overlay and flip to a "Paid" state the moment a payer settles the
      // amount QR (same cubit + WS used by the generator display screen).
      page: () => BlocProvider(
        create: (_) => serviceLocator<QRPaymentCubit>(),
        child: const MyQRCodeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.splitBills,
      page: () => const SplitBillHomeScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createSplitBill,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<SplitBillCubit>()),
          BlocProvider(create: (_) => serviceLocator<TagPayCubit>()),
        ],
        child: const CreateSplitBillScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.splitBillDetail,
      page: () => const SplitBillDetailScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.paySplitBill,
      page: () => const PaySplitBillScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.splitBillReceipt,
      page: () => const SplitBillReceiptScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.invoice,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (_) => serviceLocator<InvoiceCubit>()..loadInvoices()),
          BlocProvider(
              create: (_) =>
                  serviceLocator<TaggedInvoiceCubit>()..loadIncomingInvoices()),
        ],
        child: const InvoiceHomeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.invoiceList,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InvoiceCubit>(),
        child: const InvoiceListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createInvoice,
      page: () {
        String? serviceFeeRef;
        Invoice? editInvoice;
        final args = Get.arguments;
        if (args is Map<String, dynamic>) {
          serviceFeeRef = args['serviceFeeRef'] as String?;
          editInvoice = args['editInvoice'] as Invoice?;
        } else if (args is Invoice) {
          // The Edit action passes the Invoice directly. This used to fall
          // through the Map check and be dropped, so the carousel opened blank
          // and saving created a SECOND draft instead of editing.
          editInvoice = args;
        }
        return MultiBlocProvider(
          providers: [
            BlocProvider(
              create: (_) => serviceLocator<InvoiceCubit>(),
            ),
            BlocProvider(
              create: (_) => CreateInvoiceCubit(),
            ),
          ],
          child: CreateInvoiceCarousel(
            serviceFeeRef: serviceFeeRef,
            editInvoice: editInvoice,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // Chat/voice receipt "View receipt" deeplink (/invoice/details/:invoiceId) —
    // the invoice details screen reads the id from Get.parameters['invoiceId'].
    GetPage(
      name: '${AppRoutes.invoiceDetails}/:invoiceId',
      page: () => BlocProvider(
        create: (_) => serviceLocator<InvoiceCubit>(),
        child: InvoiceDetailsScreen(
          invoiceId: Get.parameters['invoiceId'] ?? '',
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.invoiceDetails,
      page: () {
        final args = Get.arguments;
        String invoiceId;
        bool isFromReceivedTab = true;
        if (args is Map<String, dynamic>) {
          invoiceId = args['invoiceId'] as String;
          isFromReceivedTab = args['isFromReceivedTab'] as bool? ?? true;
        } else {
          invoiceId = args as String;
        }
        return BlocProvider(
          create: (_) => serviceLocator<InvoiceCubit>(),
          child: InvoiceDetailsScreen(
            invoiceId: invoiceId,
            isFromReceivedTab: isFromReceivedTab,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.invoicePreview,
      page: () {
        final args = Get.arguments;
        Invoice? invoiceArg;
        bool showTaggedUsers = true;
        bool isNewlyCreated = false;

        if (args is Invoice) {
          invoiceArg = args;
        } else if (args is Map<String, dynamic>) {
          invoiceArg = args['invoice'] as Invoice?;
          showTaggedUsers = args['showTaggedUsers'] as bool? ?? true;
          isNewlyCreated = args['isNewlyCreated'] as bool? ?? false;
        }

        if (invoiceArg == null) {
          // Fallback to empty invoice if null
          return const SizedBox.shrink();
        }

        // Try to reuse existing cubits from navigation stack, fall back to service locator
        InvoiceCubit? invoiceCubit;
        AccountCardsSummaryCubit? accountCubit;

        try {
          invoiceCubit = Get.find<InvoiceCubit>();
        } catch (_) {
          invoiceCubit = null;
        }

        try {
          accountCubit = Get.find<AccountCardsSummaryCubit>();
        } catch (_) {
          accountCubit = null;
        }

        return MultiBlocProvider(
          providers: [
            if (invoiceCubit != null)
              BlocProvider.value(value: invoiceCubit)
            else
              BlocProvider(create: (_) => serviceLocator<InvoiceCubit>()),
            if (accountCubit != null)
              BlocProvider.value(value: accountCubit)
            else
              BlocProvider(
                  create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
          ],
          child: InvoicePreviewScreen(
            invoice: invoiceArg,
            showTaggedUsers: showTaggedUsers,
            isNewlyCreated: isNewlyCreated,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.invoicePayment,
      page: () {
        final args = Get.arguments;
        Invoice? invoice;
        bool isPrePayment = false;
        if (args is Invoice) {
          invoice = args;
        } else if (args is Map<String, dynamic>) {
          isPrePayment = args['isPrePayment'] as bool? ?? false;
          invoice = args['invoice'] as Invoice?;
        }
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<InvoiceCubit>()),
            BlocProvider(
                create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
          ],
          child: InvoicePaymentScreen(
            invoice: invoice,
            isPrePayment: isPrePayment,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.invoiceProcessing,
      page: () {
        // Handle both direct Invoice and Map<String, dynamic> arguments
        final args = Get.arguments;
        Invoice? invoiceArg;

        if (args is Invoice) {
          invoiceArg = args;
        } else if (args is Map<String, dynamic>) {
          invoiceArg = args['invoice'] as Invoice?;
        }

        if (invoiceArg == null) {
          return const SizedBox.shrink();
        }

        return InvoiceProcessingScreen(invoice: invoiceArg);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.invoiceItemPayment,
      page: () {
        final args = Get.arguments;
        final invoice = args is Invoice
            ? args
            : (args is Map<String, dynamic>
                ? args['invoice'] as Invoice?
                : null);
        if (invoice == null) return const SizedBox.shrink();
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<TaggedInvoiceCubit>()),
            BlocProvider(
                create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
          ],
          child: InvoiceItemPaymentScreen(invoice: invoice),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.invoicePaymentReceipt,
      page: () {
        final transaction = Get.arguments as Map<String, dynamic>;
        return InvoicePaymentReceiptScreen(transaction: transaction);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.incomingTaggedInvoices,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TaggedInvoiceCubit>(),
        child: const IncomingTaggedInvoicesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.outgoingTaggedInvoices,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TaggedInvoiceCubit>(),
        child: const OutgoingTaggedInvoicesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.inputPin,
      page: () {
        final recipient = Get.arguments as User;
        return serviceLocator<InputPinScreen>(param1: recipient);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.profileSettings,
      page: () => const SettingsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.languages,
      page: () => serviceLocator<LanguagesScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      // THE SUPPORT DESK. `arguments` is a TICKET ID when a desk push named
      // one — read defensively, because an agent sent here by a notification
      // must land on the queue rather than a crash if the payload is odd.
      name: AppRoutes.supportDesk,
      page: () => SupportDeskScreen(
        openTicketId: Get.arguments is String ? Get.arguments as String : null,
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      // Reached from a notification as well as from Settings.
      // `arguments` carries the ticket number when the push was about
      // one specific ticket, so the screen opens it rather than the list.
      name: AppRoutes.supportTickets,
      // Get.arguments is the ticket number when the push named one.
      // Read defensively: a malformed or absent argument must land on
      // the list, never crash the screen a waiting customer was sent to.
      page: () => SupportTicketsScreen(
        openTicketNumber:
            Get.arguments is String ? Get.arguments as String : null,
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.myAccount,
      page: () => serviceLocator<MyAccountScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.setFingerPrint,
      page: () => serviceLocator<SetFingerPrintScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      // Legacy route — consolidated onto the single Transaction-PIN screen used
      // by Settings (SET/CHANGE + "Forgot PIN?" recovery in one place).
      name: AppRoutes.changePin,
      page: () => const PinManagementScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.signUp,
      page: () => serviceLocator<SignUpScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.emailSignIn,
      page: () => serviceLocator<EmailSignInScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.passcodeLogin,
      page: () => serviceLocator<PasscodeSignInScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.passcodeSetup,
      page: () => BlocProvider(
        create: (_) => serviceLocator<IdentityCubit>(),
        child: const PasscodeSetupScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.transactionPinSetup,
      page: () => const TransactionPinSetupScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.pinManagement,
      page: () => const PinManagementScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.forgotPin,
      page: () => const ForgotPinScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.changePasscode,
      // DEPRECATED ALIAS: existing call sites use AppRoutes.changePasscode.
      // They land in the unified PasscodeFlowScreen with mode=change.
      page: () => BlocProvider(
        create: (_) => serviceLocator<IdentityCubit>(),
        child: const PasscodeFlowScreen(mode: PasscodeFlowMode.change),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.passcodeFlow,
      page: () {
        final args = Get.arguments;
        PasscodeFlowMode mode = PasscodeFlowMode.change;
        String? accountPassword;
        String? resetToken;
        if (args is PasscodeFlowScreenArgs) {
          mode = args.mode;
          accountPassword = args.accountPassword;
          resetToken = args.resetToken;
        } else if (args is Map) {
          final m = args['mode'];
          if (m is PasscodeFlowMode) mode = m;
          if (m is String) {
            mode = PasscodeFlowMode.values.firstWhere(
              (e) => e.name == m,
              orElse: () => PasscodeFlowMode.change,
            );
          }
          accountPassword = args['accountPassword'] as String?;
          resetToken = args['resetToken'] as String?;
        }
        return BlocProvider(
          create: (_) => serviceLocator<IdentityCubit>(),
          child: PasscodeFlowScreen(
            mode: mode,
            accountPassword: accountPassword,
            resetToken: resetToken,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.emailVerification,
      page: () {
        // Handle both Map arguments and direct String arguments
        final args = Get.arguments;
        String? email;
        bool codeSent = true;
        // Default skippability follows the admin toggle; an explicit isRequired
        // arg (e.g. the phone-flow forced email step) still overrides it.
        bool isRequired = FeatureFlags.isEmailVerificationRequired;
        String? secondaryPhone;

        if (args is Map) {
          final mapArgs = Map<String, dynamic>.from(args);
          email = mapArgs['email']?.toString();
          codeSent = mapArgs['codeSent'] as bool? ?? true;
          isRequired = mapArgs['isRequired'] as bool? ?? isRequired;
          secondaryPhone = mapArgs['secondaryPhone']?.toString();
        } else if (args is String) {
          email = args;
        } else {
          email = Get.parameters['email'];
        }

        return BlocProvider(
          create: (context) => serviceLocator<EmailVerificationCubit>(),
          child: EmailVerificationScreen(
            email: email,
            codeSent: codeSent,
            isRequired: isRequired,
            secondaryPhone: secondaryPhone,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.phoneVerification,
      page: () {
        // Handle both Map arguments and direct String arguments
        final args = Get.arguments;
        String? phoneNumber;
        if (args is Map<String, dynamic>) {
          phoneNumber = args['phoneNumber'] as String?;
        } else if (args is String) {
          phoneNumber = args;
        } else {
          phoneNumber = Get.parameters['phoneNumber'];
        }
        return BlocProvider(
          create: (context) => serviceLocator<PhoneVerificationCubit>(),
          child: PhoneVerificationScreen(
            phoneNumber: phoneNumber ?? '',
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // (AddPhoneNumber screen removed — phone is now captured at the
    // bottom of signup page 2 with the same country chip + SIM-hint
    // affordances inline. Route /auth/add-phone-number deprecated.)
    GetPage(
      name: AppRoutes.signIn,
      page: () => serviceLocator<PasscodeSignInScreen>(),
      transition: Transition.rightToLeft,
    ),
    // AppRoutes.otpVerification is deliberately unrouted. It pointed at a legacy
    // OTPVerificationScreen whose "Resend code" button was `onPressed: () {}` —
    // no route in the app ever navigated here, which is why a dead resend on an
    // OTP screen went unnoticed. The live OTP surfaces are the auth flow's own
    // screens. Screen and widget deleted; do not re-point this name at a stub.
    GetPage(
      name: AppRoutes.enableBiometricAccess,
      page: () => serviceLocator<EnableBiometricAccessScreen>(),
      transition: Transition.downToUp,
    ),
    GetPage(
      name: AppRoutes.passwordRecovery,
      page: () => serviceLocator<PasswordRecoveryScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createNewPassword,
      page: () => serviceLocator<CreateNewPasswordScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.verifyPasswordResetOTP,
      page: () => const VerifyPasswordResetOTPScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.selectCountry,
      page: () => serviceLocator<SelectCountryScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.facialBiometricVerification,
      page: () => serviceLocator<FacialBiometricVerificationScreen>(),
      transition: Transition.upToDown,
    ),
    GetPage(
      name: AppRoutes.faceScan,
      page: () => BlocProvider(
        create: (_) => serviceLocator<IdentityCubit>(),
        child: serviceLocator<FaceScanScreen>(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.facialLogin,
      page: () => serviceLocator<FacialLoginScreen>(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.referralDashboard,
      page: () => BlocProvider(
        create: (context) => serviceLocator<ReferralCubit>(),
        child: const ReferralDashboardScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.allReferrals,
      page: () => BlocProvider(
        create: (context) => serviceLocator<ReferralCubit>(),
        child: const AllReferralsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.lazerPoints,
      page: () => BlocProvider(
        create: (context) => serviceLocator<ReferralCubit>(),
        child: const LazerPointsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // WhatsApp Banking Routes
    GetPage(
      name: AppRoutes.whatsappBanking,
      page: () => BlocProvider(
        create: (context) => serviceLocator<WhatsAppBankingCubit>(),
        child: const WhatsAppMainScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.whatsappLinking,
      page: () => BlocProvider(
        create: (context) => serviceLocator<WhatsAppBankingCubit>(),
        child: const WhatsAppLinkingScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.whatsappSecurity,
      page: () => BlocProvider(
        create: (context) => serviceLocator<WhatsAppBankingCubit>(),
        child: const WhatsAppSecurityScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.reviewFundsTransfer,
      page: () {
        final recipient = Get.arguments as User;
        return serviceLocator<ReviewFundsTransferScreen>(param1: recipient);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      // Legacy alias. The old SendFundScreen has been removed; this route now
      // always enters the real, instrumented send-funds flow at recipient
      // selection (long flow default; short flow is admin-gated via the
      // selectRecipient route's arguments). Kept so any lingering
      // Get.toNamed(AppRoutes.sendFunds) — e.g. the OS quick action — resolves
      // instead of hitting "route not found".
      name: AppRoutes.sendFunds,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<RecipientCubit>()),
          BlocProvider(create: (_) => serviceLocator<TransferCubit>()),
        ],
        child: serviceLocator<SelectRecipientScreen>(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.chatbotTransfer,
      page: () => const ChatbotTransferScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.transferProcessing,
      page: () => const TransferProcessingScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.transferProof,
      page: () => const TransferReceiptScreen(),
      // noTransition (not fadeIn/slide): the receipt is reached via
      // Get.offAllNamed from the amount/select screen (short flow) or a
      // processing screen (long flow). Any animated transition (slide OR
      // cross-fade) keeps the OUTGOING screen visible while the receipt
      // animates in — a brief "flash" of the previous send/amount screen. The
      // receipt Scaffold is fully opaque, so an instant swap covers everything
      // immediately with nothing showing behind.
      transition: Transition.noTransition,
    ),
    GetPage(
      name: AppRoutes.initiateSendFunds,
      page: () {
        final args = Get.arguments;
        RecipientModel recipient;
        if (args is RecipientModel) {
          recipient = args;
        } else if (args is Map) {
          if (args['recipient'] is RecipientModel) {
            recipient = args['recipient'] as RecipientModel;
          } else {
            recipient = RecipientModel(
              id: (args['id'] ?? '') as String,
              name: (args['name'] ?? '') as String,
              accountNumber: (args['accountNumber'] ?? '') as String,
              bankName: (args['bankName'] ?? '') as String,
              sortCode: (args['sortCode'] ?? '') as String,
              isFavorite: (args['isFavorite'] ?? false) as bool,
              isSaved: (args['isSaved'] ?? false) as bool,
              countryCode: args['countryCode'] as String?,
              email: args['email'] as String?,
              phoneNumber: args['phoneNumber'] as String?,
              currency: args['currency'] as String?,
            );
          }
        } else {
          recipient = RecipientModel(
            id: '',
            name: '',
            accountNumber: '',
            bankName: '',
            sortCode: '',
            isFavorite: false,
          );
        }
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<TransferCubit>()),
            BlocProvider(
                create: (_) => serviceLocator<RecurringTransferCubit>()),
            BlocProvider.value(value: serviceLocator<BudgetCubit>()),
          ],
          child: serviceLocator<InitiateSendFundsScreen>(param1: recipient),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.sendFundReceipt,
      page: () {
        final transaction = Get.arguments as Transaction;
        return serviceLocator<SendFundReceiptScreen>(param1: transaction);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.transactionHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TransactionHistoryCubit>(),
        child: const DashboardTransactionHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // New Transaction History Routes (Redesigned)
    GetPage(
      name: AppRoutes.dashboardTransactionHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TransactionHistoryCubit>(),
        child: const DashboardTransactionHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.serviceTransactionHistory,
      page: () {
        final serviceType = Get.arguments as TransactionServiceType;
        return BlocProvider(
          create: (_) => serviceLocator<TransactionHistoryCubit>(),
          child: ServiceTransactionHistoryScreen(serviceType: serviceType),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // The notification deep-link loader. Resolves an id/reference into the
    // real receipt and replaces itself with it; falls back to the owning
    // service's history when the record cannot be reached. No BlocProvider —
    // it reads the repository directly and holds no list state.
    //
    // Tolerant about its arguments on purpose: this route is reached from a
    // push payload, and a malformed argument must degrade to a history screen
    // rather than throw inside a notification tap (which the user sees as the
    // tap doing nothing).
    GetPage(
      name: AppRoutes.transactionDeepLink,
      page: () {
        final raw = Get.arguments;
        final args = raw is Map ? raw : const <String, dynamic>{};
        final id = args['id']?.toString().trim() ?? '';
        final service = args['serviceType'];
        return TransactionDeepLinkScreen(
          transactionId: id,
          serviceType: service is TransactionServiceType ? service : null,
        );
      },
      transition: Transition.rightToLeft,
    ),
    // Backend-rendered statement export. Optional `initialAccountId`
    // passed via Get.arguments (Map<String, dynamic>{'accountId': ...})
    // pre-selects the account when launched from the Documents tab.
    GetPage(
      name: AppRoutes.statementExport,
      page: () {
        final args = Get.arguments;
        final initialAccountId = args is Map<String, dynamic>
            ? args['accountId'] as String?
            : (args is String ? args : null);
        // No providers here: StatementExportScreen wraps itself in
        // StatementExportHost, which is the single place the statement
        // cubits are wired for every surface.
        return StatementExportScreen(initialAccountId: initialAccountId);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.depositFunds,
      page: () {
        // Resolve the selected-card argument resiliently. Callers may pass
        // it nested under `selectedCard` (the canonical shape) OR pass the
        // card fields directly as the arguments map. A null/absent value
        // must NOT reach the GetIt factory param (it's non-nullable and
        // throws "Cannot use parameter value of type 'Null'"). Fall back to
        // the args map itself, then to an empty map.
        final rawArgs = Get.arguments;
        final args =
            rawArgs is Map<String, dynamic> ? rawArgs : <String, dynamic>{};
        final selectedCard = args['selectedCard'] is Map<String, dynamic>
            ? args['selectedCard'] as Map<String, dynamic>
            : args.isNotEmpty
                ? args
                : <String, dynamic>{};
        return BlocProvider.value(
          value: serviceLocator<DepositCubit>(),
          child: serviceLocator<DepositFundsScreen>(param1: selectedCard),
        );
      },
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: AppRoutes.withdrawFunds,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return BlocProvider(
          create: (_) => serviceLocator<WithdrawalCubit>(),
          child:
              serviceLocator<WithdrawFundsScreen>(param1: args['selectedCard']),
        );
      },
      transition: Transition.leftToRightWithFade,
    ),
    GetPage(
      name: AppRoutes.cbCurrencyExchange,
      page: () => serviceLocator<CBCurrencyExchangeScreen>(),
      transition: Transition.leftToRightWithFade,
    ),
    // Currency Exchange Routes (BLoC/Cubit)
    GetPage(
      name: AppRoutes.exchangeHome,
      page: () => BlocProvider(
        create: (_) => serviceLocator<ExchangeCubit>(),
        child: const ExchangeHomeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.exchangeRecipient,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<ExchangeCubit>()),
          // Informational, READ-ONLY exchange success prediction. Lives at the
          // route so the recipient screen can drive it from its own state once
          // bank + account are known, and so the widget never has to resolve
          // its cubit out of the GetIt container at build time.
          BlocProvider(
              create: (_) => serviceLocator<ExchangePredictionCubit>()),
        ],
        child: const ExchangeRecipientScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.exchangeProcessing,
      // Fresh cubit per processing-screen mount — the host screen has
      // already done its PIN validation; this screen owns the entire
      // post-PIN execution lifecycle (RPC + WS subscription).
      page: () => BlocProvider(
        create: (_) => serviceLocator<ExchangeCubit>(),
        child: const ExchangeProcessingScreen(),
      ),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.exchangeReceipt,
      page: () => const ExchangeReceiptScreen(),
      transition: Transition.zoom,
    ),
    // Chat/voice "View receipt" deeplink (/exchange/receipt/:id) — the receipt
    // card from chat has no CurrencyTransaction to pass, only the id, so this
    // loader fetches it via GetTransactionStatus then renders the shared
    // ExchangeReceiptScreen. Mirrors the /invoice/details/:invoiceId pattern.
    GetPage(
      name: '${AppRoutes.exchangeReceipt}/:id',
      page: () => ExchangeReceiptByRefScreen(
        reference: Get.parameters['id'] ?? '',
      ),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.exchangeDetail,
      // The detail screen is now a receipt-style view with no cubit
      // interaction (the Repeat-Transaction CTA that needed ExchangeCubit
      // was removed). No BlocProvider wrapper needed.
      page: () => const ExchangeDetailScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.exchangeHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<ExchangeCubit>(),
        child: const ExchangeHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.currencyDeposit,
      page: () {
        final currencyCode = Get.arguments as String;
        return serviceLocator<CurrencyDepositScreen>(param1: currencyCode);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.purchaseGiftCard,
      page: () {
        // Two arg shapes: a plain GiftCardBrand (normal buy) or a
        // PurchaseGiftCardArgs bundle (repeat purchase carrying the
        // locked amount). Dispatching on type keeps the route
        // backwards-compatible with every existing call site.
        final args = Get.arguments;
        if (args is PurchaseGiftCardArgs) {
          return PurchaseGiftCardScreen(
            brand: args.brand,
            lockedAmount: args.lockedAmount,
            pinnedProvider: args.pinnedProvider,
          );
        }
        return PurchaseGiftCardScreen(brand: args as GiftCardBrand);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.giftCardFromReference,
      page: () => BlocProvider(
        create: (_) => serviceLocator<GiftCardCubit>(),
        child: GiftCardFromReferenceScreen(
          reference: (Get.arguments is String)
              ? Get.arguments as String
              : ((Get.arguments as Map?)?['reference']?.toString() ?? ''),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.giftCardDetails,
      page: () {
        final giftCard = Get.arguments as GiftCard;
        return BlocProvider(
          create: (_) => serviceLocator<GiftCardCubit>(),
          child: GiftCardDetailsScreen(giftCard: giftCard),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.giftCardSaleReceipt,
      page: () {
        // Two arg shapes, like the purchase route: a bare sale, or a bundle
        // carrying a reason that has not been persisted on the row yet.
        final args = Get.arguments;
        final screen = args is GiftCardSaleReceiptArgs
            ? GiftCardSaleReceiptScreen(
                sale: args.sale,
                reasonOverride: args.reasonOverride,
              )
            : GiftCardSaleReceiptScreen(sale: args as GiftCardSale);
        // The receipt subscribes to GiftCardCubit for its live status updates,
        // so it needs the cubit in scope. This was the ONLY gift-card route
        // that did not provide one — opening the receipt threw
        // ProviderNotFoundError and showed the red error screen instead. Every
        // sibling route wraps the same way.
        return BlocProvider(
          create: (_) => serviceLocator<GiftCardCubit>(),
          child: screen,
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.giftCardPurchaseProcessing,
      page: () {
        final args = Get.arguments as GiftCardPurchaseArgs;
        return BlocProvider(
          create: (_) => serviceLocator<GiftCardCubit>(),
          child: GiftCardPurchaseProcessingScreen(purchaseArgs: args),
        );
      },
      transition: Transition.fade,
    ),
    GetPage(
      name: AppRoutes.giftCardSellProcessing,
      page: () {
        final sale = Get.arguments as GiftCardSale;
        return BlocProvider(
          create: (_) => serviceLocator<GiftCardCubit>(),
          child: GiftCardSellProcessingScreen(initialSale: sale),
        );
      },
      transition: Transition.fade,
    ),
    GetPage(
      name: AppRoutes.myGiftCards,
      page: () => BlocProvider(
        create: (_) => serviceLocator<GiftCardCubit>(),
        child: serviceLocator<MyGiftCardsScreen>(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.sellGiftCard,
      page: () {
        final card = Get.arguments as SellableCard?;
        return BlocProvider(
          create: (_) => serviceLocator<GiftCardCubit>(),
          child: SellGiftCardScreen(preselectedCard: card),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.mySales,
      page: () => BlocProvider(
        create: (_) => serviceLocator<GiftCardCubit>(),
        child: const MySalesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // International transfer routes removed — now handled by /exchange/* flow
    GetPage(
      name: AppRoutes.depositMethodSelection,
      page: () => const DepositMethodSelectionScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.depositAmount,
      page: () => const DepositAmountScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.depositReview,
      page: () => const DepositReviewScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.depositSuccess,
      page: () => const DepositSuccessScreen(),
      transition: Transition.rightToLeft,
    ),
    // Stock Exchange Routes
    GetPage(
      name: AppRoutes.stockDetails,
      page: () {
        final args = StockDetailsRouteArgs.parse(Get.arguments);
        return BlocProvider(
          create: (_) =>
              serviceLocator<StockCubit>()..loadStockDetails(args.stock.symbol),
          child: serviceLocator<StockDetailsScreen>(
            param1: args.stock,
            param2: args.investCollectionId,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockTrade,
      page: () => BlocProvider(
        create: (_) => serviceLocator<StockCubit>(),
        child: const InvestAssetHubScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockTradeAmount,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<StockCubit>(),
          child: const StockTradeFlowScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockTradePayment,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<StockCubit>(),
          child: serviceLocator<StockTradePaymentScreen>(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockTradeReview,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<StockCubit>(),
          child: serviceLocator<StockTradeReviewScreen>(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockTradeReceipt,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<StockCubit>(),
          child: serviceLocator<StockTradeReceiptScreen>(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockPortfolio,
      page: () => BlocProvider(
        create: (_) => serviceLocator<StockCubit>()..loadPortfolio(),
        child: const InvestActivityScreen(
          section: InvestActivitySection.portfolio,
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockWatchlist,
      page: () => BlocProvider(
        create: (_) => serviceLocator<StockCubit>()..loadWatchlists(),
        child: const InvestActivityScreen(
          section: InvestActivitySection.watchlist,
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockOrders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<StockCubit>()..loadOrders(),
        child: const InvestActivityScreen(
          section: InvestActivitySection.orders,
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockNews,
      page: () => BlocProvider(
        create: (_) => serviceLocator<StockCubit>()..loadMarketNews(),
        child: const InvestActivityScreen(
          section: InvestActivitySection.news,
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.stockChartDetails,
      page: () {
        final stock = Get.arguments as Stock;
        return BlocProvider(
          create: (_) =>
              serviceLocator<StockCubit>()..loadStockDetails(stock.symbol),
          child: serviceLocator<StockChartDetailsScreen>(param1: stock),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cryptoChartDetails,
      page: () {
        final crypto = Get.arguments as Crypto;
        return BlocProvider(
          create: (context) => serviceLocator<CryptoCubit>(),
          child: serviceLocator<CryptoChartDetailsScreen>(param1: crypto),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // NOTE: the old /pay-invoice route was removed — nothing navigated to it,
    // and its repository sent no PIN/verification-token/idempotency key against
    // an RPC the backend never implemented. All invoice payments go through
    // the invoice-details / quick-pay flows.
    // AI Scan to Pay routes
    GetPage(
      name: AppRoutes.aiScanToPay,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AiScanCubit>(),
        child: const AiScanToPayScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.aiScanCamera,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AiScanCubit>(),
        child: const AiScanCameraScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Unified intelligent-scan confirm screen. Receives the resolved
    // ScanPaymentIntent via Get.arguments. AccountCardsSummaryCubit is
    // provided here for the source-account selector (it's also global, but
    // providing locally keeps this route self-contained for deep links).
    GetPage(
      name: AppRoutes.aiScanConfirm,
      page: () {
        final intent = Get.arguments as scan_entities.ScanPaymentIntent;
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<AiScanCubit>()),
            BlocProvider(
                create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
          ],
          child: AiScanConfirmScreen(intent: intent),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // Unified receipt. Receives the PaymentReceipt via Get.arguments.
    GetPage(
      name: AppRoutes.aiScanReceipt,
      page: () {
        final receipt = Get.arguments as scan_entities.PaymentReceipt;
        return AiScanReceiptScreen(receipt: receipt);
      },
      transition: Transition.rightToLeft,
    ),
    // GetPage(
    //   name: AppRoutes.aiScanPayment,
    //   page: () {
    //     final paymentInstruction = Get.arguments as PaymentInstruction;
    //     return BlocProvider(
    //       create: (_) => serviceLocator<AiScanCubit>(),
    //       child: AiScanPaymentScreen(paymentInstruction: paymentInstruction),
    //     );
    //   },
    //   transition: Transition.rightToLeft,
    // ),
    // GetPage(
    //   name: AppRoutes.aiScanPaymentSuccess,
    //   page: () {
    //     final args = Get.arguments as Map<String, dynamic>;
    //     return BlocProvider(
    //       create: (_) => serviceLocator<AiScanCubit>(),
    //       child: AiScanPaymentSuccessScreen(
    //         paymentInstruction: args['paymentInstruction'] as PaymentInstruction,
    //         transactionId: args['transactionId'] as String,
    //       ),
    //     );
    //   },
    //   transition: Transition.rightToLeft,
    // ),

    // Group Account routes
    // Note: Using BlocProvider.value() instead of BlocProvider(create:) because
    // GroupAccountCubit is a singleton. Using create: would dispose the singleton
    // when navigating away, causing "cubit is closed" errors.
    GetPage(
      name: AppRoutes.groupAccount,
      page: () => BlocProvider.value(
        value: serviceLocator<GroupAccountCubit>(),
        // Note: loadUserGroups() is called by GroupAccountListScreen when auth state is available
        child: const GroupAccountListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.groupDetails,
      page: () {
        // Guarded like contributionDetails and makePayment below, and for the
        // same reason — this was the last route in the family still doing a
        // bare cast.
        //
        // `Get.arguments` is GLOBAL in GetX, not per-route: a modal, a sheet
        // or another navigation can leave it null by the time this builder
        // runs. `null as String` then throws inside the page builder, which
        // paints a blank grey screen the user cannot navigate out of — the
        // one reported after paying a due contribution from the dashboard and
        // coming back, where the payment flow's own routes and sheets sit
        // between setting the argument and this rebuild.
        //
        // A String id is the contract; a Map with a groupId is accepted too
        // rather than refused, because that is the shape every sibling route
        // in this file takes and the mistake is easy to make.
        final raw = Get.arguments;
        final groupId = raw is String
            ? raw.trim()
            : (raw is Map ? (raw['groupId'] as String? ?? '').trim() : '');
        if (groupId.isEmpty) {
          popMissingArgs('this group');
          return const Scaffold(backgroundColor: Color(0xFF0A0A0A));
        }
        // Note: loadGroupDetails is called in GroupDetailsScreen's initState
        return BlocProvider.value(
          value: serviceLocator<GroupAccountCubit>(),
          child: GroupDetailsScreen(groupId: groupId),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createGroup,
      page: () => BlocProvider.value(
        value: serviceLocator<GroupAccountCubit>(),
        child:
            const GroupAccountListScreen(), // This will be replaced with CreateGroupScreen later
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.contributionDetails,
      page: () {
        // Guarded for exactly the reason makePayment below is: an unguarded
        // `Get.arguments as Map<String, dynamic>` throws inside the page builder
        // for ANY caller passing something else (a bare id String, or a deep
        // link with no arguments at all), and a builder that throws paints a
        // blank grey screen the user cannot navigate out of. Degrade to a clean
        // pop with a message instead.
        final args = safeArgs<Map<String, dynamic>>() ?? const {};
        final contributionId = args['contributionId'] as String? ?? '';
        final contribution = args['contribution'] as Contribution?;
        if (contributionId.isEmpty) {
          popMissingArgs('this contribution');
          return const Scaffold(backgroundColor: Color(0xFF0A0A0A));
        }
        return BlocProvider.value(
          value: serviceLocator<GroupAccountCubit>(),
          child: ContributionDetailsScreen(
            contributionId: contributionId,
            contribution: contribution,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // ── Lazerfunds ────────────────────────────────────────────────────────
    //
    // Named routes exist so NOTIFICATIONS can land on the fund. The feature
    // itself still pushes its screens directly; these are the doors a deep
    // link comes through.
    GetPage(
      name: AppRoutes.lazerfunds,
      page: () => const UpliftHomeScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.lazerfundDetails,
      page: () {
        // Guarded exactly like contributionDetails above: an unguarded cast
        // throws inside the page builder for any caller passing something
        // else, and a builder that throws paints a blank grey screen the user
        // cannot navigate out of.
        final args = safeArgs<Map<String, dynamic>>() ?? const {};
        final fundId = (args['fundId'] as String? ?? '').trim();
        if (fundId.isEmpty) {
          popMissingArgs('this fund');
          return const Scaffold(backgroundColor: Color(0xFF0A0A0A));
        }
        return UpliftDetailScreen(
          fundId: fundId,
          applicationId: args['applicationId'] as String?,
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.makePayment,
      page: () {
        // Guarded: entering this MONEY route without arguments (deep link /
        // notification resolver) used to throw the cast and grey-screen.
        final args = safeArgs<Map<String, dynamic>>() ?? const {};
        final contributionId = args['contributionId'] as String? ?? '';
        final contribution = args['contribution'] as Contribution?;
        if (contributionId.isEmpty) {
          popMissingArgs('this payment');
          return const Scaffold(backgroundColor: Color(0xFF0A0A0A));
        }
        return BlocProvider.value(
          value: serviceLocator<GroupAccountCubit>(),
          child: MakePaymentScreen(
            contributionId: contributionId,
            contribution: contribution,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // Insurance routes
    GetPage(
      name: AppRoutes.insurance,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InsuranceCubit>(),
        child: const InsuranceListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insuranceDetails,
      page: () {
        final insurance = Get.arguments as Insurance;
        return BlocProvider(
          create: (_) => serviceLocator<InsuranceCubit>(),
          child: InsurancePolicyDetailView(insurance: insurance),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // AppRoutes.insuranceEdit removed: MyCover.ai has no policy-update
    // endpoint, so the "Edit Policy" screen wrote to local state only and
    // misled users. Renewal / cancellation are the supported actions.
    GetPage(
      name: AppRoutes.insurancePayment,
      page: () {
        final insurance = Get.arguments as Insurance;
        return BlocProvider(
          create: (_) => serviceLocator<InsuranceCubit>(),
          child: InsurancePaymentScreen(insurance: insurance),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // InsurancePaymentProcessingScreen removed — PIN flow now handled
    // inline via TransactionPinMixin in CreateInsurancePolicyCarousel
    GetPage(
      name: AppRoutes.insurancePaymentConfirmation,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        final payment = args['payment'] as InsurancePayment;
        final receiptUrl = args['receiptUrl'] as String? ?? '';
        return BlocProvider(
          create: (_) => serviceLocator<InsuranceCubit>(),
          child: InsurancePaymentConfirmationScreen(
            payment: payment,
            receiptUrl: receiptUrl,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // AppRoutes.createClaim removed: claims are filed via the
    // provider's hosted webview (MyCoverClaimBottomSheet) so they always
    // carry the customer_id + policy_id payload MyCover needs to tie
    // the claim back to the user. The legacy in-app form let users
    // create orphan claims with no customer scope.
    // AppRoutes.insuranceTerms removed: terms are now shown in an
    // in-app webview bottom sheet (InsuranceTermsBottomSheet) sourced
    // from the admin-configured terms link. The legacy hardcoded
    // route + screen has been deleted.
    GetPage(
      name: AppRoutes.insuranceGuide,
      page: () => const InsuranceGuideScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insuranceFaq,
      page: () => const InsuranceFaqScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insuranceContact,
      page: () {
        final insurance = Get.arguments as Insurance;
        return InsuranceContactScreen(insurance: insurance);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insuranceDocuments,
      page: () {
        final insurance = Get.arguments as Insurance;
        return InsuranceDocumentsScreen(insurance: insurance);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insuranceClaimTracking,
      page: () {
        final claim = Get.arguments as InsuranceClaim;
        return InsuranceClaimTrackingScreen(claim: claim);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insuranceHowItWorks,
      page: () => const InsuranceHowItWorksScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insuranceCreditLifeClaim,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return BlocProvider(
          create: (_) => serviceLocator<InsuranceCubit>(),
          child: FileCreditLifeClaimScreen(
            policyId: args['policyId'] as String,
            policyNumber: args['policyNumber'] as String? ?? '',
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insuranceAllPolicies,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InsuranceCubit>(),
        child: const InsuranceAllPoliciesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Phase D — user-facing operational APIs
    GetPage(
      name: AppRoutes.insuranceMyClaims,
      page: () => BlocProvider(
        create: (_) => serviceLocator<MyClaimsCubit>(),
        child: const MyClaimsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insurancePurchaseHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PurchaseHistoryCubit>(),
        child: const PurchaseHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.insurancePurchaseDetail,
      page: () {
        final id = (Get.arguments as String?) ?? '';
        return PurchaseDetailUserScreen(purchaseId: id);
      },
      transition: Transition.rightToLeft,
    ),

    // Airtime routes
    GetPage(
      name: AppRoutes.airtime,
      page: () => FeatureGateGuard(
        gate: FeatureFlags.featurePrefix('bill', 'airtime'),
        title: 'Airtime',
        builder: (_) => (() => BlocProvider(
              create: (_) => serviceLocator<AirtimeCubit>(),
              child: const AirtimeScreen(),
            ))(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimePaymentConfirmation,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeCubit>(),
        child: const AirtimePaymentConfirmationScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // P2P airtime transfer (send airtime from your line to another number).
    GetPage(
      name: AppRoutes.airtimeTransfer,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeCubit>(),
        child: const AirtimeTransferScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeTransferReview,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeCubit>(),
        child: const AirtimeTransferReviewScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeCubit>(),
        child: const AirtimeHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeDetails,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeCubit>(),
        child: const AirtimeDetailsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeBeneficiaries,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeCubit>(),
        child: const AirtimeBeneficiariesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeAutoRecharge,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeCubit>(),
        child: const AirtimeAutoRechargeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeReminders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeReminderCubit>(),
        child: const AirtimeRemindersScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeCreateReminder,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<AirtimeCubit>()),
          BlocProvider(create: (_) => serviceLocator<AirtimeReminderCubit>()),
        ],
        child: const CreateAirtimeReminderScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // ePIN (Recharge card printing) routes
    GetPage(
      name: AppRoutes.epinHome,
      page: () => FeatureGateGuard(
        gate: FeatureFlags.featurePrefix('bill', 'epin'),
        title: 'Recharge card printing',
        builder: (_) => (() => BlocProvider(
              create: (_) => serviceLocator<EPinCubit>(),
              child: const EPinHomeScreen(),
            ))(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.epinProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EPinCubit>(),
        child: const EPinProcessingScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.epinReceipt,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EPinCubit>(),
        child: const EPinReceiptScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.epinOrders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EPinCubit>(),
        child: const EPinOrdersScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Betting (Fund betting account) routes
    GetPage(
      name: AppRoutes.bettingHome,
      page: () => FeatureGateGuard(
        gate: FeatureFlags.featurePrefix('bill', 'betting'),
        title: 'Betting top-up',
        builder: (_) => (() => BlocProvider(
              create: (_) => serviceLocator<BettingCubit>(),
              child: const BettingHomeScreen(),
            ))(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bettingReview,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<BettingCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
        ],
        child: const BettingReviewScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bettingProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BettingCubit>(),
        child: const BettingProcessingScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bettingReceipt,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BettingCubit>(),
        child: const BettingReceiptScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bettingHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BettingCubit>(),
        child: const BettingHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bettingBeneficiaries,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BettingCubit>(),
        child: const BettingBeneficiariesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Bulk SMS routes
    GetPage(
      name: AppRoutes.bulkSms,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BulkSmsCubit>(),
        child: const BulkSmsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bulkSmsBuyCredits,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BulkSmsCubit>(),
        child: const BuyCreditsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bulkSmsCompose,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BulkSmsCubit>(),
        child: const ComposeCampaignScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bulkSmsReview,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BulkSmsCubit>(),
        child: const CampaignReviewScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bulkSmsProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BulkSmsCubit>(),
        child: const CampaignProcessingScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bulkSmsReceipt,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BulkSmsCubit>(),
        child: const CampaignReceiptScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bulkSmsCampaigns,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BulkSmsCubit>(),
        child: const CampaignsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bulkSmsCampaignDetail,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BulkSmsCubit>(),
        child: const CampaignDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.bulkSmsSenderIds,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BulkSmsCubit>(),
        child: const SenderIdsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // International Airtime routes
    GetPage(
      name: AppRoutes.intlAirtimeCountrySelection,
      page: () => BlocProvider(
        create: (_) => serviceLocator<IntlAirtimeCubit>(),
        child: const IntlCountrySelectionScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.intlAirtimePurchase,
      page: () => BlocProvider(
        create: (_) => serviceLocator<IntlAirtimeCubit>(),
        child: const IntlAirtimePurchaseScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.intlAirtimeReview,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<IntlAirtimeCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
        ],
        child: const IntlReviewScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.intlAirtimeReceipt,
      page: () => const IntlReceiptScreen(),
      transition: Transition.rightToLeft,
    ),

    // Airtime-to-Cash routes (Dual Provider: VTU Africa + Automation)
    GetPage(
      name: AppRoutes.airtimeToCash,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeToCashCubit>(),
        child: const AirtimeToCashProviderSelectScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeToCashProviderSelect,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeToCashCubit>(),
        child: const AirtimeToCashProviderSelectScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeToCashVtuafrica,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeToCashCubit>(),
        child: const VtuafricaAirtimeToCashScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeToCashVtuafricaTransfer,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeToCashCubit>(),
        child: const VtuafricaTransferScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeToCashAutomation,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeToCashCubit>(),
        child: const AutomationAirtimeToCashScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeToCashPending,
      page: () => const AirtimeToCashPendingScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeToCashProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeToCashCubit>(),
        child: const A2CProcessingScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.airtimeToCashResult,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AirtimeToCashCubit>(),
        child: const A2CResultScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // AutoSave routes
    GetPage(
      name: AppRoutes.autoSave,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AutoSaveCubit>(),
        child: const AutoSaveDashboardScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createAutoSaveRule,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<AutoSaveCubit>()),
          // Bank Inflow trigger: linked banks + mandate state (same
          // singletons the Beam flow shares).
          BlocProvider.value(value: serviceLocator<OpenBankingCubit>()),
          BlocProvider.value(value: serviceLocator<MandateCubit>()),
        ],
        child: const CreateAutoSaveRuleScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.editAutoSaveRule,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AutoSaveCubit>(),
        child: const EditAutoSaveRuleScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.autoSaveRuleReview,
      page: () => const AutoSaveRuleReviewScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.autoSaveRuleProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AutoSaveCubit>(),
        child: const AutoSaveRuleProcessingScreen(),
      ),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.autoSaveRuleReceipt,
      page: () => const AutoSaveRuleReceiptScreen(),
      transition: Transition.fadeIn,
    ),
    // Transactions History — distinct surface from All Rules now.
    // Rules and transactions are different concepts: rules are the
    // declarative configs that fire (manually or on schedule); each
    // fire becomes a transaction. The Transactions History page
    // lists every fire across every rule, with filters / search /
    // detail bottom sheet.
    GetPage(
      name: AppRoutes.autoSaveTransactions,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AutoSaveCubit>(),
        child: const AutoSaveTransactionsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.autoSaveDetails,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AutoSaveCubit>(),
        child: const AutoSaveRuleDetailsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.autoSaveRulesList,
      page: () => BlocProvider(
        create: (_) => serviceLocator<AutoSaveCubit>(),
        child: const AutoSaveRulesListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Batch Transfer routes
    GetPage(
      name: AppRoutes.batchTransfer,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BatchTransferCubit>(),
        child: const BatchTransferScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.batchTransferReview,
      page: () => const BatchTransferReviewScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.batchTransferProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BatchTransferCubit>(),
        child: const BatchTransferProcessingScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.batchTransferReceipt,
      page: () => const BatchTransferReceiptScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.batchTransferHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BatchTransferCubit>(),
        child: const BatchTransferHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.batchTransferDetail,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BatchTransferCubit>(),
        child: const BatchTransferDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Saved Batches (drafts) routes
    GetPage(
      name: AppRoutes.savedBatches,
      page: () => BlocProvider(
        create: (_) => serviceLocator<SavedBatchesCubit>(),
        child: const SavedBatchesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.savedBatchDetail,
      page: () => BlocProvider(
        create: (_) => serviceLocator<SavedBatchDetailCubit>(),
        child: const SavedBatchDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Detailed batch receipt + per-item drilldown
    GetPage(
      name: AppRoutes.batchReceiptDetailed,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BatchReceiptCubit>(),
        child: const BatchReceiptDetailedScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.batchItemReceipt,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BatchReceiptCubit>(),
        child: const BatchItemReceiptScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Recurring Transfer routes
    GetPage(
      name: AppRoutes.recurringTransfers,
      page: () => BlocProvider(
        create: (_) => serviceLocator<RecurringTransferCubit>(),
        child: const RecurringTransfersListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.recurringTransferDetail,
      page: () => BlocProvider(
        create: (_) => serviceLocator<RecurringTransferCubit>(),
        child: const RecurringTransferDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Statistics routes
    GetPage(
      name: AppRoutes.statisticsSpendingDetail,
      page: () => BlocProvider.value(
        value: serviceLocator<StatisticsCubit>(),
        child: const SpendingDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.statisticsMonthlyTrends,
      page: () => BlocProvider.value(
        value: serviceLocator<StatisticsCubit>(),
        child: const MonthlyTrendsDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.statisticsCategoryAnalysis,
      page: () => BlocProvider.value(
        value: serviceLocator<StatisticsCubit>(),
        child: CategoryAnalysisDetailScreen(
          analysisType:
              (Get.arguments as Map<String, dynamic>?)?['type'] as String? ??
                  'expense',
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.statisticsComparison,
      page: () => BlocProvider.value(
        value: serviceLocator<StatisticsCubit>(),
        child: const ComparisonDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Category management route
    GetPage(
      name: AppRoutes.categoryManagement,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CategoryManagementCubit>(),
        child: const CategoryManagementScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Budget routes
    GetPage(
      name: AppRoutes.budgetList,
      // Naira-only: a budget is measured against categorised spending, which
      // comes from open banking (Nigeria-only). Guarded at the ROUTE because
      // the account notification resolver lands here directly, so gating the
      // analytics grid alone would leave a push notification open.
      page: () => LocaleGateGuard(
        title: 'Budgets',
        builder: (_) => BlocProvider.value(
          value: serviceLocator<BudgetCubit>(),
          child: const BudgetListScreen(),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createBudget,
      page: () => BlocProvider.value(
        value: serviceLocator<BudgetCubit>(),
        child: const CreateBudgetScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.budgetDetail,
      page: () => BlocProvider.value(
        value: serviceLocator<BudgetCubit>(),
        child: const BudgetDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.budgetAIInsights,
      // Naira-only, and reached from three places besides the analytics grid:
      // the budget list screen's own AI button, the budget detail screen's,
      // and the grid card above the feature tiles.
      page: () => LocaleGateGuard(
        title: 'Budget AI insights',
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: serviceLocator<BudgetCubit>()),
            BlocProvider.value(value: serviceLocator<StatisticsCubit>()),
          ],
          child: const BudgetAIInsightsScreen(),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    // Budget Reminders (Alerts) route
    GetPage(
      name: AppRoutes.budgetReminders,
      page: () => BlocProvider.value(
        value: serviceLocator<BudgetCubit>(),
        child: const BudgetRemindersScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Financial Goals routes
    GetPage(
      name: AppRoutes.financialGoals,
      // Naira-only, and the commerce notification resolver lands here.
      page: () => LocaleGateGuard(
        title: 'Goals',
        builder: (_) => BlocProvider.value(
          value: serviceLocator<BudgetCubit>(),
          child: const FinancialGoalsScreen(),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    // Recurring Bills routes
    GetPage(
      name: AppRoutes.recurringBills,
      page: () => BlocProvider.value(
        value: serviceLocator<BudgetCubit>(),
        child: const RecurringBillsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Credit Score route
    GetPage(
      name: AppRoutes.creditScore,
      page: () => BlocProvider.value(
        value: serviceLocator<OpenBankingCubit>(),
        child: CreditScoreScreen(
          userId:
              (Get.arguments as Map<String, dynamic>?)?['userId'] as String? ??
                  '',
          showAllSources: (Get.arguments
                  as Map<String, dynamic>?)?['showAllSources'] as bool? ??
              false,
          linkedAccountId: (Get.arguments
              as Map<String, dynamic>?)?['linkedAccountId'] as String?,
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    // Open Banking routes
    GetPage(
      name: AppRoutes.linkedBanks,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        return BlocProvider.value(
          value: serviceLocator<OpenBankingCubit>(),
          child: open_banking.LinkedAccountsScreen(
            userId: args?['userId'] as String? ?? '',
            accessToken: args?['accessToken'] as String? ?? '',
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.linkBank,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        return BlocProvider.value(
          value: serviceLocator<OpenBankingCubit>(),
          child: open_banking.LinkBankScreen(
            userId: args?['userId'] as String? ?? '',
            accessToken: args?['accessToken'] as String? ?? '',
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.openBankingConnect,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        return BlocProvider.value(
          value: serviceLocator<OpenBankingCubit>(),
          child: open_banking.LinkedAccountsScreen(
            userId: args?['userId'] as String? ?? '',
            accessToken: args?['accessToken'] as String? ?? '',
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // Tag Pay routes
    GetPage(
      name: AppRoutes.tagPay,
      page: () => BlocProvider(
        create: (context) => serviceLocator<TagPayCubit>(),
        child: const TagPayHomeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Escrow routes
    GetPage(
      name: AppRoutes.escrow,
      page: () => BlocProvider(
        create: (context) => serviceLocator<EscrowCubit>(),
        child: const EscrowHomeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.escrowCreate,
      page: () => BlocProvider(
        create: (context) => serviceLocator<EscrowCubit>(),
        child: const CreateEscrowDealScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.escrowDetail,
      page: () => BlocProvider(
        create: (context) => serviceLocator<EscrowCubit>(),
        child: const EscrowDealDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Chat/voice receipt "View receipt" deeplink (/escrow/detail/:reference) —
    // the escrow detail screen reads the id from Get.parameters['reference'].
    GetPage(
      name: '${AppRoutes.escrowDetail}/:reference',
      page: () => BlocProvider(
        create: (context) => serviceLocator<EscrowCubit>(),
        child: const EscrowDealDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.escrowReceipt,
      page: () => const EscrowReceiptScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.escrowInvoice,
      page: () => const EscrowInvoiceScreen(),
      transition: Transition.rightToLeft,
    ),
    // Two-sided offers: listing page. Arguments {'offerId'|'shareToken'}, and
    // a path-param variant for web/universal-link handoffs
    // (https://lazervault.app/escrow/offer/{token} → /escrow/offer/:shareToken).
    GetPage(
      name: AppRoutes.escrowOfferView,
      page: () => BlocProvider(
        create: (context) => serviceLocator<EscrowCubit>(),
        child: const EscrowOfferViewScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // LazerSpray join-by-link. The room screen shares
    // https://lazervault.app/lazerspray/join?code=XXXXXX; this is where that
    // lands. LazerSpray previously had no named route, so the link had
    // nowhere to go even once the OS handed it to the app.
    GetPage(
      name: AppRoutes.lazerSprayJoin,
      page: () {
        final args = Get.arguments;
        final code = args is Map ? args['code'] as String? : args as String?;
        return BlocProvider(
          create: (_) => serviceLocator<SprayMeCubit>(),
          child: JoinSessionScreen(initialCode: code),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: '${AppRoutes.escrowOfferView}/:shareToken',
      page: () => BlocProvider(
        create: (context) => serviceLocator<EscrowCubit>(),
        child: const EscrowOfferViewScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Publish an offer (args {'direction': sell_offer|buy_request}).
    GetPage(
      name: AppRoutes.escrowOfferCreate,
      page: () => BlocProvider(
        create: (context) => serviceLocator<EscrowCubit>(),
        child: const CreateEscrowOfferScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Offers inbox (created + received listings/requests).
    GetPage(
      name: AppRoutes.escrowOffers,
      page: () => BlocProvider(
        create: (context) => serviceLocator<EscrowCubit>(),
        child: const EscrowOffersListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createTag,
      page: () => BlocProvider(
        create: (context) => serviceLocator<TagPayCubit>(),
        child: const CreateTagScreenRedesigned(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.tagAmount,
      page: () => BlocProvider(
        create: (context) => serviceLocator<TagPayCubit>(),
        child: const TagAmountScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.tagPaymentConfirmation,
      page: () {
        final tag = Get.arguments as UserTagEntity;
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<TagPayCubit>()),
            BlocProvider(
                create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
          ],
          child: TagPaymentConfirmationScreen(tag: tag),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.tagPaymentReceipt,
      page: () => const TagPaymentReceiptScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.tagCreationProcessing,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<TagPayCubit>(),
          child: const TagCreationProcessingScreen(),
        );
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.tagCreationReceipt,
      page: () => const TagCreationReceiptScreen(),
      transition: Transition.zoom,
    ),

    // QR Pay routes
    GetPage(
      name: AppRoutes.qrPayHome,
      page: () {
        return BlocProvider(
          create: (context) =>
              serviceLocator<QRPaymentCubit>()..getRecentActivity(),
          child: const QRPayHomeScreen(),
        );
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.generateQR,
      page: () {
        return BlocProvider.value(
          value: serviceLocator<QRPaymentCubit>(),
          child: const GenerateQRScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.qrDisplay,
      // The display screen reads QRPaymentCubit (status stream / cancel) —
      // without this provider the route threw ProviderNotFoundException.
      page: () => BlocProvider.value(
        value: serviceLocator<QRPaymentCubit>(),
        child: const QRDisplayScreen(),
      ),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.scanQR,
      page: () {
        return BlocProvider.value(
          value: serviceLocator<QRPaymentCubit>(),
          child: const ScanQRScreen(),
        );
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.qrPaymentConfirmation,
      page: () {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<QRPaymentCubit>()),
            BlocProvider(
                create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
          ],
          child: const QRPaymentConfirmationScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.qrPaymentProcessing,
      page: () {
        return BlocProvider.value(
          value: serviceLocator<QRPaymentCubit>(),
          child: const QRPaymentProcessingScreen(),
        );
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.qrPaymentReceipt,
      page: () => const QRPaymentReceiptScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.generatedQRHistory,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<QRPaymentCubit>(),
          child: const GeneratedQRHistoryScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.qrPaymentsHistory,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<QRPaymentCubit>(),
          child: const QRPaymentsHistoryScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // IDPay routes
    GetPage(
      name: AppRoutes.idPayHome,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<IDPayCubit>()..getMyIDPays(),
          child: const IDPayHomeScreen(),
        );
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.createIdPay,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<IDPayCubit>(),
          child: const CreateIDPayScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.idPayCreated,
      page: () => const IDPayCreatedScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.idPayLookup,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<IDPayCubit>(),
          child: const IDPayLookupScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.idPayPayment,
      page: () {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<IDPayCubit>()),
            BlocProvider(
                create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
          ],
          child: const IDPayPaymentScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.idPayReceipt,
      page: () => const IDPayReceiptScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.idPayDetails,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<IDPayCubit>(),
          child: const IDPayDetailsScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // IDPay Organization routes
    GetPage(
      name: AppRoutes.idPayOrganizations,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<IDPayCubit>(),
          child: const IDPayOrganizationScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createIdPayOrganization,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<IDPayCubit>(),
          child: const CreateOrganizationScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.idPayOrganizationDetails,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<IDPayCubit>(),
          child: const IDPayOrganizationDetailsScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // Contactless Payment routes
    GetPage(
      // ContactlessPaymentHomeScreen self-provides its own cubit (loads
      // getMyContactlessPayments), so no BlocProvider wrapper is needed here.
      name: AppRoutes.contactlessPay,
      page: () => const ContactlessPaymentHomeScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cardAcceptance,
      page: () => const CardAcceptanceScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.contactlessPayCreate,
      page: () => BlocProvider(
        create: (_) => ContactlessPaymentCubit(
          repository: serviceLocator<ContactlessPaymentRepository>(),
          // Realtime session updates — bypassing DI here previously forced
          // permanent 1s degraded polling.
          wsService: serviceLocator<ContactlessWebSocketService>(),
        ),
        child: const CreatePaymentSessionScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.contactlessPayReader,
      page: () => const NfcReaderScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.contactlessPayHistory,
      page: () => BlocProvider(
        create: (_) => ContactlessPaymentCubit(
          repository: serviceLocator<ContactlessPaymentRepository>(),
          // Realtime session updates — bypassing DI here previously forced
          // permanent 1s degraded polling.
          wsService: serviceLocator<ContactlessWebSocketService>(),
        ),
        child: const contactless_history.PaymentHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Bills Hub route
    GetPage(
      name: AppRoutes.billsHub,
      page: () => const BillsHubScreen(),
      transition: Transition.rightToLeft,
    ),

    // Electricity Bill Payment routes
    GetPage(
      name: AppRoutes.electricityBillHome,
      page: () => FeatureGateGuard(
        gate: FeatureFlags.featurePrefix('bill', 'electricity'),
        title: 'Electricity',
        builder: (_) => (() {
          return MultiBlocProvider(
            providers: [
              BlocProvider(
                  create: (_) => serviceLocator<ElectricityBillCubit>()),
              BlocProvider(create: (_) => serviceLocator<BeneficiaryCubit>()),
            ],
            child: const ElectricityBillHomeScreen(),
          );
        })(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.electricityBillMeterInput,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<ElectricityBillCubit>(),
          child: const MeterInputScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.electricityBillConfirmation,
      page: () {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<ElectricityBillCubit>()),
            BlocProvider(create: (_) => serviceLocator<BeneficiaryCubit>()),
            BlocProvider(create: (_) => serviceLocator<AutoRechargeCubit>()),
          ],
          child: const PaymentConfirmationScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.electricityBillProcessing,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<ElectricityBillCubit>(),
          child: const PaymentProcessingScreen(),
        );
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.electricityBillReceipt,
      page: () => BlocProvider(
        create: (_) => serviceLocator<ElectricityBillCubit>(),
        child: const bill_receipt.PaymentReceiptScreen(),
      ),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.electricityBillHistory,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<ElectricityBillCubit>(),
          child: const PaymentHistoryScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.electricityBillBeneficiaries,
      page: () {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<BeneficiaryCubit>()),
            BlocProvider(
                create: (_) =>
                    serviceLocator<AutoRechargeCubit>()..getAutoRecharges()),
          ],
          child: const BeneficiariesScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    // The standalone electricity add-beneficiary screen was removed:
    // beneficiaries are saved from the payment flow (verified meters only).
    GetPage(
      name: AppRoutes.electricityBillAutoRecharge,
      page: () {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<AutoRechargeCubit>()),
            BlocProvider(create: (_) => serviceLocator<ElectricityBillCubit>()),
          ],
          child: const AutoRechargeListScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.electricityBillReminders,
      page: () {
        return BlocProvider(
          create: (_) => serviceLocator<ReminderCubit>(),
          child: const RemindersScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.electricityBillCreateReminder,
      page: () {
        return MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => serviceLocator<BeneficiaryCubit>()),
            BlocProvider(create: (_) => serviceLocator<ReminderCubit>()),
            BlocProvider(create: (_) => serviceLocator<ElectricityBillCubit>()),
          ],
          child: const CreateReminderScreen(),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // Vendor Campaigns — launch-day promotions at partner venues.
    //
    // Wrapped in FeatureGateGuard so the gate that hides the TILE also closes
    // the deep link: a gate on the hub alone is decorative while a push
    // notification can still open the flow behind it. The guard also builds
    // the screen lazily, so a withheld feature never constructs its cubit or
    // fires its first request.
    // EVENT TICKETING.
    //
    // Every page is wrapped in FeatureGateGuard on the SAME quick-service gate
    // that hides the tile, so turning the service off from the dashboard
    // closes the deep links in one move — a gate on the hub alone is
    // decorative while a push notification can still open the flow behind it.
    // The guard also builds lazily, so a withheld feature never constructs its
    // cubit or fires a request.
    //
    // ONE CUBIT PER PAGE, from the service locator's FACTORY: each screen owns
    // and closes its own, which is why the registration is a factory and not a
    // singleton.
    GetPage(
      name: AppRoutes.ticketing,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'Events',
        builder: (_) => BlocProvider(
          create: (_) => serviceLocator<TicketingCubit>(),
          child: const EventsScreen(),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.ticketingHost,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'Host',
        // The host arrives as a QUERY parameter — see AppRoutes.ticketingHost
        // for why it is not a path segment. An empty one renders the ordinary
        // discover list rather than a page titled with nothing.
        builder: (_) => BlocProvider(
          create: (_) => serviceLocator<TicketingCubit>(),
          child: EventsScreen(organiser: Get.parameters['host'] ?? ''),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.ticketingMyTickets,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'My tickets',
        builder: (_) => BlocProvider(
          create: (_) => serviceLocator<TicketingCubit>(),
          child: const MyTicketsScreen(),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.ticketingMyEvents,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'My events',
        builder: (_) => BlocProvider(
          create: (_) => serviceLocator<TicketingCubit>(),
          child: const MyEventsScreen(),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.ticketingCreate,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'Create event',
        builder: (_) => BlocProvider(
          create: (_) => serviceLocator<TicketingCubit>(),
          child: const CreateEventScreen(),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.ticketingDetail,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'Event',
        // The id comes from the PATH PARAMETER, and a deep link with none is
        // answered by the screen's own error state rather than by constructing
        // a request for the empty string.
        builder: (_) => BlocProvider(
          create: (_) => serviceLocator<TicketingCubit>(),
          child: EventDetailScreen(eventId: Get.parameters['eventId'] ?? ''),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.ticketingOrganiser,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'Event earnings',
        builder: (_) => BlocProvider(
          create: (_) => serviceLocator<TicketingCubit>(),
          child: OrganiserEventScreen(eventId: Get.parameters['eventId'] ?? ''),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.ticketingEdit,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'Edit event',
        builder: (_) {
          // The event arrives as an argument. A direct deep link has none, and
          // the screen needs the loaded event to know what is frozen — so this
          // sends the organiser to their list rather than building a form over
          // a null.
          final arg = Get.arguments;
          if (arg is! tk.TicketEvent) {
            return const MyEventsScreen();
          }
          return BlocProvider(
            create: (_) => serviceLocator<TicketingCubit>(),
            child: EditEventScreen(event: arg),
          );
        },
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.ticketingAttendees,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'Guest list',
        builder: (_) => BlocProvider(
          create: (_) => serviceLocator<TicketingCubit>(),
          child: EventAttendeesScreen(eventId: Get.parameters['eventId'] ?? ''),
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.ticketingCheckIn,
      page: () => FeatureGateGuard(
        gate: 'quick_service_ticketing',
        title: 'Check in',
        // No BlocProvider: the scanner awaits the repository directly so the
        // answer is on screen the instant it is known. A rebuild between a
        // steward and "let this person in?" is the wrong place for one — the
        // same reasoning the vendor scanner records.
        builder: (_) => CheckInScreen(eventId: Get.parameters['eventId'] ?? ''),
      ),
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.vendorCampaigns,
      page: () => FeatureGateGuard(
        // The quick-service gate, not a feature_ prefix: this is the same
        // switch that hides the tile, so turning the service off from the
        // dashboard closes the deep link in the same move.
        gate: 'quick_service_vendorCampaigns',
        title: 'Vendor Campaigns',
        builder: (_) => BlocProvider(
          create: (_) => serviceLocator<VendorCampaignCubit>(),
          child: const VendorCampaignsScreen(),
        ),
      ),
      transition: Transition.rightToLeft,
    ),

    // Crowdfund routes
    GetPage(
      name: AppRoutes.crowdfund,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CrowdfundCubit>()..loadCrowdfunds(),
        child: const CrowdfundHomeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.crowdfundList,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CrowdfundCubit>()..loadCrowdfunds(),
        child: const CrowdfundListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.crowdfundDetails,
      page: () {
        // Callers that already hold the campaign row (list card,
        // quick-view sheet, dashboard strip) pass a map so the detail
        // header paints on the first frame. A bare String id is still
        // accepted for cold entries — deep links, notification taps.
        //
        // Parsed DEFENSIVELY, because a throw here is invisible.
        //
        // `args as String` on a null, and `args['crowdfundId'] as String` on a
        // map without that key, both throw inside the page builder. On a deep
        // link that throw is caught by PendingDeepLink.consumeAndNavigate and
        // turned into a trip to the notifications feed — so a shared campaign
        // link lands the supporter somewhere unrelated with no error, which
        // reads as the link being broken. Resolve what we can and let the
        // screen's own empty state explain the rest.
        final args = Get.arguments;
        final rawId =
            args is Map ? args['crowdfundId'] : (args is String ? args : null);
        final crowdfundId = rawId is String ? rawId.trim() : '';
        final initialCrowdfund =
            args is Map ? args['crowdfund'] as Crowdfund? : null;
        return BlocProvider(
          create: (_) {
            final cubit = serviceLocator<CrowdfundCubit>();
            // An empty id means the arguments were not what any caller
            // should send. Skip the load rather than asking the server for
            // campaign "" — the screen renders its error state, which says
            // something, instead of a spinner that never resolves.
            if (crowdfundId.isNotEmpty) cubit.loadCrowdfundDetails(crowdfundId);
            return cubit;
          },
          child: CrowdfundDetailsScreen(
            crowdfundId: crowdfundId,
            initialCrowdfund: initialCrowdfund,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createCrowdfund,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CrowdfundCubit>(),
        child: const CreateCrowdfundCarousel(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.donationPayment,
      page: () {
        final crowdfund = Get.arguments as Crowdfund;
        return BlocProvider(
          create: (_) => serviceLocator<CrowdfundCubit>(),
          child: DonationPaymentScreen(crowdfund: crowdfund),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.donationProcessing,
      page: () {
        final crowdfund = Get.arguments as Crowdfund;
        return BlocProvider.value(
          value: serviceLocator<CrowdfundCubit>(),
          child: DonationProcessingScreen(crowdfund: crowdfund),
        );
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.donationReceipt,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return BlocProvider.value(
          value: serviceLocator<CrowdfundCubit>(),
          child: DonationReceiptScreen(
            donation: args['donation'] as CrowdfundDonation,
            receipt: args['receipt'] as CrowdfundReceipt?,
            crowdfund: args['crowdfund'] as Crowdfund,
          ),
        );
      },
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.crowdfundLeaderboard,
      page: () => BlocProvider(
        create: (_) => serviceLocator<LeaderboardCubit>(),
        child: const CrowdfundLeaderboardScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.crowdfundStatistics,
      page: () => const CrowdfundStatisticsScreen(),
    ),
    GetPage(
      name: AppRoutes.crowdfundMyCampaigns,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CrowdfundCubit>(),
        child: const MyCampaignsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.crowdfundMyDonations,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CrowdfundCubit>(),
        child: const MyDonationsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.crowdfundNotificationChannels,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return BlocProvider(
          create: (_) => serviceLocator<CrowdfundCubit>(),
          child: NotificationChannelsScreen(
            crowdfundId: args['crowdfundId'] as String,
            crowdfundTitle: args['crowdfundTitle'] as String,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.crowdfundReport,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return BlocProvider(
          create: (_) => serviceLocator<CrowdfundCubit>(),
          child: CrowdfundReportScreen(
            crowdfund: args['crowdfund'] as Crowdfund,
            statistics: args['statistics'] as CrowdfundStatistics?,
            donations: args['donations'] as List<CrowdfundDonation>?,
            campaignUrl: args['campaignUrl'] as String?,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),

    GetPage(
      name: AppRoutes.crowdfundAppeal,
      page: () {
        final args = (Get.arguments as Map<String, dynamic>?) ?? const {};
        return CrowdfundAppealScreen(
          campaign: args['crowdfund'] as Crowdfund,
          // The data source directly rather than through the cubit: an appeal
          // is a two-call flow of its own (read mine, submit one) that no
          // other screen shares, and threading it through CrowdfundCubit
          // would put two more states on a bloc every campaign screen
          // listens to.
          dataSource: serviceLocator<CrowdfundGrpcDataSource>(),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // Public Groups & Group Leaderboard Routes
    GetPage(
      name: AppRoutes.publicGroups,
      page: () => BlocProvider.value(
        value: serviceLocator<GroupAccountCubit>(),
        child: const PublicGroupsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.groupLeaderboard,
      page: () => BlocProvider.value(
        value: serviceLocator<GroupAccountCubit>(),
        child: const GroupLeaderboardScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Card Management Routes
    GetPage(
      name: AppRoutes.cardCreationForm,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CardCubit>(),
        child: const CardCreationFormScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cardCreationReceipt,
      page: () => BlocProvider.value(
        value: serviceLocator<CardCubit>(),
        child: const CardCreationReceiptScreen(),
      ),
      transition: Transition.zoom,
    ),

    // Lock Funds Routes
    GetPage(
      name: AppRoutes.lockFunds,
      page: () => BlocProvider(
        create: (_) => serviceLocator<LockFundsCubit>(),
        child: const LockFundsListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.lockFundReceipt,
      page: () => const LockFundReceiptScreen(),
      transition: Transition.zoom,
    ),
    // Open ONE plan from its id.
    //
    // The AppRoutes constant existed with no GetPage behind it, so every
    // PiggyVault notification could only ever land on the list. A push payload
    // carries `lock_fund_id` and nothing else, so the route has to take an id
    // and fetch — LockFundDetailsScreen itself needs a hydrated LockFund,
    // which no payload can build.
    //
    // Accepts a bare String or a Map with `lock_fund_id` / `lockFundId`,
    // because the resolver, a universal link's query string and any in-app
    // caller all spell arguments differently. An empty id falls through to
    // the list rather than opening a detail screen that can only fail.
    GetPage(
      name: AppRoutes.lockFundDetails,
      page: () {
        final args = Get.arguments;
        var id = '';
        if (args is String) {
          id = args.trim();
        } else if (args is Map) {
          id = (args['lock_fund_id'] ?? args['lockFundId'] ?? args['id'] ?? '')
              .toString()
              .trim();
        }
        return BlocProvider(
          create: (_) => serviceLocator<LockFundsCubit>(),
          child: id.isEmpty
              ? const LockFundsListScreen()
              : LockFundDetailsByIdScreen(lockFundId: id),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // Voice Enrollment Routes
    GetPage(
      name: AppRoutes.voiceActivationPrompt,
      page: () {
        final storage = serviceLocator<FlutterSecureStorage>();
        return FutureBuilder<String?>(
          future: storage.read(key: 'user_id'),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Scaffold(
                body: Center(child: LazerVaultLoader.small()),
              );
            }
            final userId = snapshot.data ?? '';
            return FutureBuilder<String?>(
              future: storage.read(key: 'voice_activation_skips'),
              builder: (context, skipSnapshot) {
                final skipCountStr = skipSnapshot.data ?? '0';
                return VoiceActivationPromptScreen(
                  userId: userId,
                  isMandatory: (int.tryParse(skipCountStr) ?? 0) >= 3,
                );
              },
            );
          },
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.voiceEnrollment,
      page: () {
        // Callers can pass {'openVoiceSheetOnComplete': false} to make enrollment
        // POP BACK to the launcher (e.g. Voice Settings) on completion — refreshing
        // the enrolled status there — instead of the onboarding default of clearing
        // the stack to the dashboard and auto-opening the voice command sheet.
        // Anything else / no args keeps the onboarding default (true).
        final args = Get.arguments;
        final openSheet =
            !(args is Map && args['openVoiceSheetOnComplete'] == false);
        return BlocProvider(
          create: (_) => serviceLocator<VoiceEnrollmentCubit>(),
          child: VoiceEnrollmentCarouselScreen(
            openVoiceSheetOnComplete: openSheet,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.voiceSettings,
      page: () => BlocProvider(
        create: (_) => serviceLocator<VoiceSettingsCubit>(),
        child: const VoiceSettingsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.voiceCloning,
      page: () => const VoiceCloningScreen(),
      transition: Transition.rightToLeft,
    ),

    // Family Account Routes
    GetPage(
      name: AppRoutes.familyAccounts,
      page: () => BlocProvider(
        create: (_) => serviceLocator<FamilyAccountCubit>(),
        child: const FamilyAccountsListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.groupJoinLink,
      page: () {
        // Token arrives either as a bare string (deep-link replay) or in an
        // args map; tolerate both so a caller can't silently open an empty
        // screen.
        final args = Get.arguments;
        final token = args is String
            ? args
            : (args is Map ? (args['token']?.toString() ?? '') : '');
        return BlocProvider.value(
          value: serviceLocator<GroupAccountCubit>(),
          child: GroupJoinLinkScreen(token: token),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.familyInvitations,
      page: () => BlocProvider(
        create: (_) => serviceLocator<FamilyAccountCubit>(),
        child: const FamilyPendingInvitationsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.familySentInvitations,
      page: () {
        // Optional familyId narrows the inviter-side history to a single
        // family; otherwise the screen aggregates across every family
        // the user admins. Caller passes via Get.arguments.
        final args = Get.arguments as Map<String, dynamic>?;
        final familyId = args?['familyId'] as String?;
        return BlocProvider(
          create: (_) => serviceLocator<FamilyAccountCubit>(),
          child: FamilySentInvitationsScreen(familyId: familyId),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      // New consolidated create + fund + add-members flow.
      name: AppRoutes.familyCreate,
      page: () => BlocProvider(
        create: (_) => serviceLocator<FamilyAccountCubit>(),
        child: const CreateFamilyAccountCarousel(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      // Legacy route kept so existing callers keep working, but it now serves
      // the new consolidated carousel (the old multi-wizard is retired).
      name: AppRoutes.familySetup,
      page: () => BlocProvider(
        create: (_) => serviceLocator<FamilyAccountCubit>(),
        child: const CreateFamilyAccountCarousel(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.familyArchivedAccounts,
      page: () => BlocProvider(
        create: (_) => serviceLocator<FamilyAccountCubit>(),
        child: const FamilyArchivedAccountsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.familyActivationSetup,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final familyId = args?['familyId'] as String? ?? '';
        return BlocProvider(
          create: (_) => serviceLocator<FamilyAccountCubit>(),
          child: FamilyActivationSetupScreen(familyId: familyId),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.familyDetails,
      page: () {
        // Get familyId from arguments
        final args = Get.arguments as Map<String, dynamic>?;
        final familyId = args?['familyId'] as String? ?? '';

        return BlocProvider(
          create: (_) => serviceLocator<FamilyAccountCubit>(),
          child: FamilyAccountDetailScreen(familyId: familyId),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.familyAddMember,
      page: () => BlocProvider(
        create: (_) => serviceLocator<FamilyAccountCubit>(),
        child: FamilyAddMemberScreen(
          familyId: Get.parameters['familyId'] ?? '',
          familyName: Get.parameters['familyName'],
        ),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.familyInviteMemberFlow,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        final familyId = args?['familyId'] as String? ?? '';
        final familyName = args?['familyName'] as String?;
        // Null when the caller did not know the mode; the step then falls
        // back to showing the field, which the server still guards.
        final mode = args?['fundDistributionMode'] as String?;

        return BlocProvider(
          create: (_) => serviceLocator<FamilyAccountCubit>(),
          child: FamilyInviteMemberFlowScreen(
            familyId: familyId,
            familyName: familyName,
            fundDistributionMode: mode,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.familyEditMemberLimits,
      page: () {
        // Get arguments
        final args = Get.arguments as Map<String, dynamic>?;
        final familyId = args?['familyId'] as String? ?? '';
        final member = args?['member'] as FamilyMember?;

        return BlocProvider(
          create: (_) => serviceLocator<FamilyAccountCubit>(),
          child: FamilyEditMemberLimitsScreen(
            familyId: familyId,
            member: member!,
          ),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // Two-Factor Authentication Routes
    // (The standalone TwoFactorSetupScreen was removed — authenticator/SMS/email
    // 2FA setup now completes via bottom sheets on TwoFactorSettingsScreen.)
    GetPage(
      name: AppRoutes.twoFactorVerification,
      page: () {
        final args = Get.arguments as Map<String, dynamic>?;
        return TwoFactorVerificationScreen(
          twoFactorToken: args?['twoFactorToken'] as String? ?? '',
          userEmail: args?['userEmail'] as String?,
          userFirstName: args?['userFirstName'] as String?,
        );
      },
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.twoFactorSettings,
      page: () => const TwoFactorSettingsScreen(),
      transition: Transition.rightToLeft,
    ),

    // Social Linking Routes
    GetPage(
      name: AppRoutes.linkedSocialAccounts,
      page: () => BlocProvider(
        create: (_) => serviceLocator<SocialLinkingCubit>(),
        child: const LinkedAccountsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // KYC verification — the single refactored BVN screen (Mono Prove over
    // HTTP). The old "proceed to BVN" intro (ProgressiveKYCScreen) and the
    // legacy IdVerificationScreen are retired; kycProgressive / kycVerifyId now
    // redirect here so any lingering navigation still lands on the working flow.
    GetPage(
      name: AppRoutes.kycProgressive,
      page: () => const BVNVerificationScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.kycVerifyId,
      page: () => const BVNVerificationScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.kycBVNVerification,
      page: () => const BVNVerificationScreen(),
      transition: Transition.rightToLeft,
    ),

    // Mandatory signup BVN capture — verified independently (Flutterwave VA
    // mint) before the dashboard is reachable. Its own screen provisions the
    // KYCCubit internally, so no BlocProvider wrapping is needed here.
    GetPage(
      name: AppRoutes.bvnSignup,
      page: () => const BVNSignupScreen(),
      transition: Transition.rightToLeft,
    ),

    // Cable TV routes
    GetPage(
      name: AppRoutes.cableTVHome,
      page: () => FeatureGateGuard(
        gate: FeatureFlags.featurePrefix('bill', 'cable_tv'),
        title: 'Cable TV',
        builder: (_) => (() => BlocProvider(
              create: (_) => serviceLocator<CableTVCubit>(),
              child: const CableTVHomeScreen(),
            ))(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cableTVSmartCardInput,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CableTVCubit>(),
        child: const SmartCardInputScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cableTVPackageSelection,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CableTVCubit>(),
        child: const PackageSelectionScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cableTVPaymentConfirmation,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CableTVCubit>(),
        child: const CableTVPaymentConfirmationScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cableTVPaymentProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CableTVCubit>(),
        child: const CableTVPaymentProcessingScreen(),
      ),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.cableTVPaymentReceipt,
      page: () => const CableTVPaymentReceiptScreen(),
      transition: Transition.zoom,
    ),
    // Cable TV beneficiaries / auto-recharge / reminders / history
    GetPage(
      name: AppRoutes.cableTVBeneficiaries,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (_) => serviceLocator<CableTVBeneficiaryCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<CableTVAutoRechargeCubit>()),
        ],
        child: const CableTVBeneficiariesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cableTVAutoRecharge,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CableTVAutoRechargeCubit>(),
        child: const CableTVAutoRechargeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cableTVAutoRechargeCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (_) => serviceLocator<CableTVBeneficiaryCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<CableTVAutoRechargeCubit>()),
          BlocProvider(create: (_) => serviceLocator<CableTVCubit>()),
        ],
        child: const CreateCableTVAutoRechargeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cableTVReminders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CableTVReminderCubit>(),
        child: const CableTVRemindersScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cableTVReminderCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<CableTVReminderCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<CableTVBeneficiaryCubit>()),
          BlocProvider(create: (_) => serviceLocator<CableTVCubit>()),
        ],
        child: const CreateCableTVReminderScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.cableTVHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CableTVCubit>(),
        child: const CableTVHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Education routes
    GetPage(
      name: AppRoutes.educationHome,
      page: () => FeatureGateGuard(
        gate: FeatureFlags.featurePrefix('bill', 'education'),
        title: 'Education PINs',
        builder: (_) => (() => BlocProvider(
              create: (_) => serviceLocator<EducationCubit>(),
              child: const EducationHomeScreen(),
            ))(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.educationPurchase,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EducationCubit>(),
        child: const EducationPurchaseScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.educationPaymentConfirmation,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EducationCubit>(),
        child: const EducationPaymentConfirmationScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.educationPaymentProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EducationCubit>(),
        child: const EducationPaymentProcessingScreen(),
      ),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.educationPinResult,
      page: () => const EducationPinResultScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.educationHistory,
      page: () => BlocProvider(
        // Reuse the registered EducationRepository singleton — the old
        // hand-wiring called `serviceLocator<GrpcClient>()` without the
        // `commerceGrpcClient` instance name, which crashed the screen
        // on open.
        create: (context) =>
            EducationHistoryCubit(serviceLocator<EducationRepository>())
              ..loadHistory(),
        child: const EducationHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.educationPinDetails,
      page: () => const EducationPinDetailsScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.educationSavedCandidates,
      page: () => const EducationSavedCandidatesScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.educationReminders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EducationReminderCubit>(),
        child: const EducationRemindersScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.educationRemindersCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (_) => serviceLocator<EducationBeneficiaryCubit>()),
          BlocProvider(create: (_) => serviceLocator<EducationReminderCubit>()),
        ],
        child: const CreateEducationReminderScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Water Bill routes
    GetPage(
      name: AppRoutes.waterBillHome,
      page: () => FeatureGateGuard(
        gate: FeatureFlags.featurePrefix('bill', 'water'),
        title: 'Water Bill',
        builder: (_) => (() => BlocProvider(
              create: (_) => serviceLocator<WaterBillCubit>(),
              child: const WaterBillHomeScreenNew(),
            ))(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.waterBillCustomerInput,
      page: () => BlocProvider(
        create: (_) => serviceLocator<WaterBillCubit>(),
        child: const WaterBillCustomerInputScreenNew(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.waterBillPaymentConfirmation,
      page: () => BlocProvider(
        create: (_) => serviceLocator<WaterBillCubit>(),
        child: const WaterBillPaymentConfirmationScreenNew(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.waterBillPaymentProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<WaterBillCubit>(),
        child: const WaterBillPaymentProcessingScreen(),
      ),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.waterBillPaymentReceipt,
      page: () => const WaterBillPaymentReceiptScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.waterBillHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<WaterBillCubit>(),
        child: const WaterBillHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.waterBillSavedAccounts,
      page: () => const WaterSavedAccountsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.waterBillAutoRecharge,
      page: () => BlocProvider(
        create: (_) => serviceLocator<WaterAutoRechargeCubit>(),
        child: const WaterAutoRechargeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.waterBillAutoRechargeCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<WaterBeneficiaryCubit>()),
          BlocProvider(create: (_) => serviceLocator<WaterAutoRechargeCubit>()),
        ],
        child: const CreateWaterAutoRechargeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.waterBillReminders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<WaterReminderCubit>(),
        child: const WaterRemindersScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.waterBillRemindersCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<WaterBeneficiaryCubit>()),
          BlocProvider(create: (_) => serviceLocator<WaterReminderCubit>()),
        ],
        child: const CreateWaterReminderScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Internet Bill routes
    GetPage(
      name: AppRoutes.internetBillHome,
      page: () => FeatureGateGuard(
        gate: FeatureFlags.featurePrefix('bill', 'internet'),
        title: 'Internet',
        builder: (_) => (() => BlocProvider(
              create: (_) => serviceLocator<InternetBillCubit>(),
              child: const InternetBillHomeScreen(),
            ))(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.internetAccountInput,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InternetBillCubit>(),
        child: const InternetAccountInputScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.internetPackageSelection,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InternetBillCubit>(),
        child: const InternetPackageSelectionScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.internetPaymentConfirmation,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InternetBillCubit>(),
        child: const InternetPaymentConfirmationScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.internetPaymentProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InternetBillCubit>(),
        child: const InternetPaymentProcessingScreen(),
      ),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.internetPaymentReceipt,
      page: () => const InternetPaymentReceiptScreen(),
      transition: Transition.zoom,
    ),
    // Internet bill sub-pages — mirror data bundles' saved/rollover/
    // reminders/history. Each screen is self-contained (its own
    // BlocProvider where needed), so the landing doesn't have to
    // preload cubits it doesn't use.
    GetPage(
      name: AppRoutes.internetBillSaved,
      // Cubits are provided at route-level so State methods (edit
      // nickname, delete, pull-to-refresh) can `context.read<...>()`
      // via the State's outer BuildContext — inlining the
      // MultiBlocProvider in the screen's build() caused "Could not
      // find the correct Provider<InternetBeneficiaryCubit>" because
      // State.context sits above its own build() subtree.
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (_) => serviceLocator<InternetBeneficiaryCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<InternetAutoRechargeCubit>()),
        ],
        child: const InternetSavedBeneficiariesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.internetBillRollover,
      page: () => const InternetRolloverScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.internetBillRolloverCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (_) => serviceLocator<InternetBeneficiaryCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<InternetAutoRechargeCubit>()),
          BlocProvider(create: (_) => serviceLocator<InternetBillCubit>()),
        ],
        child: const CreateInternetRolloverScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.internetBillReminders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InternetReminderCubit>(),
        child: const InternetRemindersScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.internetBillReminderCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<InternetReminderCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<InternetBeneficiaryCubit>()),
        ],
        child: const CreateInternetReminderScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.internetBillHistory,
      page: () => const InternetHistoryScreen(),
      transition: Transition.rightToLeft,
    ),

    // Data Bundles routes
    GetPage(
      name: AppRoutes.dataBundlesHome,
      // Wrap in a BlocProvider so the landing's history strips can
      // dispatch loadDataPurchaseHistory and rebuild on state changes.
      page: () => FeatureGateGuard(
        gate: FeatureFlags.featurePrefix('bill', 'data'),
        title: 'Data Bundles',
        builder: (_) => (() => BlocProvider(
              create: (_) => serviceLocator<DataBundlesCubit>(),
              child: const DataBundlesHomeScreen(),
            ))(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.dataBundlesPlanSelection,
      page: () => BlocProvider(
        create: (_) => serviceLocator<DataBundlesCubit>(),
        child: const DataPlanSelectionScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.dataBundlesRecipientInput,
      page: () => const DataRecipientInputScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.dataBundlesPaymentConfirmation,
      page: () => BlocProvider(
        create: (_) => serviceLocator<DataBundlesCubit>(),
        child: const DataPaymentConfirmationScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.dataBundlesPaymentProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<DataBundlesCubit>(),
        child: const DataPaymentProcessingScreen(),
      ),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.dataBundlesPaymentReceipt,
      // The BlocProvider is NOT optional, and its absence was the bug.
      //
      // The receipt re-reads its status with context.read<DataBundlesCubit>()
      // — from pull-to-refresh and from the BillStatusAutoRefresh poll. GetX
      // gives each route its own subtree, so the provider on the processing
      // screen above is not an ancestor of this one, and that read threw
      // ProviderNotFoundException every single time.
      //
      // Both callers swallow it: the poll catches everything by design
      // ("a failed poll is indistinguishable from not settled yet"), and a
      // throw out of onRefresh just retracts the spinner. So a data purchase
      // that had completed six seconds after it was requested sat on
      // "Processing" for ever, and pulling to refresh did nothing — while the
      // push notification, which comes from the server, correctly said it had
      // succeeded. Confirmed in prod: bill_payments row for
      // DATA-1791892188-37826830 was `completed` at 11:49:53 with the receipt
      // still showing Processing an hour later.
      //
      // It is the only one of the five data routes that lacked this.
      page: () => BlocProvider(
        create: (_) => serviceLocator<DataBundlesCubit>(),
        child: const DataPaymentReceiptScreen(),
      ),
      transition: Transition.zoom,
    ),
    // International Data — consolidated single-screen flow. Backend is
    // Reloadly-backed (GetIntlDataOperators / GetIntlDataBundles /
    // BuyIntlData on UtilityPaymentsService). Screen progressively
    // reveals sections as each step resolves — matches the intl_airtime
    // consolidated pattern per UX directive.
    GetPage(
      name: AppRoutes.intlDataCountrySelection,
      page: () => BlocProvider(
        create: (_) => serviceLocator<IntlDataCubit>(),
        child: IntlDataPurchaseScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Intl-data receipt — reused by both the live purchase flow and the
    // data history bottom sheet's "View Receipt" action. Mirrors
    // AppRoutes.intlAirtimeReceipt registration.
    GetPage(
      name: AppRoutes.intlDataReceipt,
      page: () => const IntlDataReceiptScreen(),
      transition: Transition.zoom,
    ),
    // Intl-data checkout — recipient phone input + review + txPin.
    GetPage(
      name: AppRoutes.intlDataCheckout,
      page: () => BlocProvider(
        create: (_) => serviceLocator<IntlDataCubit>(),
        child: const IntlDataCheckoutScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Intl-data processing — fires the buy RPC and shows step animation.
    GetPage(
      name: AppRoutes.intlDataProcessing,
      page: () => BlocProvider(
        create: (_) => serviceLocator<IntlDataCubit>(),
        child: const IntlDataProcessingScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Alias route — intlDataPurchase resolves to the same page as the
    // country-selection step. Registering both names lets the history
    // sheet's "Repeat Purchase" code match the intl_airtime convention
    // (AppRoutes.intlAirtimePurchase) without a special-case.
    GetPage(
      name: AppRoutes.intlDataPurchase,
      page: () => BlocProvider(
        create: (_) => serviceLocator<IntlDataCubit>(),
        child: IntlDataPurchaseScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Quick-action shortcuts on the data landing. All route to the
    // Coming Soon screen until the dedicated screens are cloned from
    // the airtime equivalents (airtime_beneficiaries_screen,
    // airtime_auto_recharge_screen, airtime_reminders_screen). Keeping
    // these registered now prevents "Route not defined" crashes when
    // users tap the chips on the landing.
    // Data-scoped Rollover / Contacts / Reminders. Each MUST be fully
    // distinct from airtime equivalents — per product direction users
    // should never see airtime contacts mixed into data purchases or
    // vice-versa. Backend work required before these have real screens:
    //   * data_beneficiaries table + CRUD RPCs (per-variation saves)
    //   * data_rollovers table + worker (variation-locked schedule)
    //   * data_reminders table + timer worker (bundle-expiry-aware)
    // Until those tables land we render dedicated scoped Coming Soon
    // screens that make the scoping boundary explicit.
    // Data-scoped beneficiaries / rollover (auto-recharge) / reminders.
    // Each is a real screen now backed by `DataBeneficiaryRemoteDataSource`
    // (gRPC via commerce-gateway, port 50061). Beneficiaries and rollover
    // share their cubits across the screen tree so badges and lists stay
    // in sync after mutations.
    GetPage(
      name: AppRoutes.dataBundlesBeneficiaries,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<DataBeneficiaryCubit>()),
          BlocProvider(create: (_) => serviceLocator<DataAutoRechargeCubit>()),
        ],
        child: const DataBeneficiariesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.dataBundlesRollover,
      page: () => BlocProvider(
        create: (_) => serviceLocator<DataAutoRechargeCubit>(),
        child: const DataAutoRechargeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.dataBundlesRolloverCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<DataBeneficiaryCubit>()),
          BlocProvider(create: (_) => serviceLocator<DataAutoRechargeCubit>()),
          BlocProvider(create: (_) => serviceLocator<DataBundlesCubit>()),
        ],
        child: const CreateDataAutoRechargeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.dataBundlesReminders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<DataReminderCubit>(),
        child: const DataRemindersScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.dataBundlesReminderCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<DataReminderCubit>()),
          BlocProvider(create: (_) => serviceLocator<DataBeneficiaryCubit>()),
        ],
        child: const CreateDataReminderScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // Data history — real screen consuming DataBundlesCubit's
    // loadDataPurchaseHistory / cachedPurchases SWR cache. Scope arg
    // ('all' | 'local' | 'intl') filters the list.
    GetPage(
      name: AppRoutes.dataBundlesHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<DataBundlesCubit>(),
        child: const DataBundlesHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.autoRenewManagement,
      page: () => const AutoRenewManagementScreen(),
      transition: Transition.rightToLeft,
    ),
    // International data management screens — reuse data cubits with
    // client-side country_code filtering.
    GetPage(
      name: AppRoutes.intlDataBeneficiaries,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<DataBeneficiaryCubit>()),
          BlocProvider(create: (_) => serviceLocator<DataAutoRechargeCubit>()),
        ],
        child: const IntlDataBeneficiariesScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.intlDataAutoRecharge,
      page: () => BlocProvider(
        create: (_) => serviceLocator<DataAutoRechargeCubit>(),
        child: const IntlDataAutoRechargeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.intlDataAutoRechargeCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<DataBeneficiaryCubit>()),
          BlocProvider(create: (_) => serviceLocator<DataAutoRechargeCubit>()),
          BlocProvider(create: (_) => serviceLocator<DataBundlesCubit>()),
        ],
        child: const CreateDataAutoRechargeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.intlDataReminders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<DataReminderCubit>(),
        child: const IntlDataRemindersScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.intlDataReminderCreate,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<DataReminderCubit>()),
          BlocProvider(create: (_) => serviceLocator<DataBeneficiaryCubit>()),
        ],
        child: const CreateDataReminderScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Subscription Tracker routes
    GetPage(
      name: AppRoutes.subscriptionDashboard,
      page: () => const SubscriptionDashboardScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.subscriptionDetail,
      page: () => const SubscriptionDetailScreen(),
      transition: Transition.rightToLeft,
    ),

    // ================== Business Analytics Routes ==================
    GetPage(
      name: AppRoutes.businessAnalytics,
      page: () => BlocProvider(
        create: (_) => serviceLocator<BusinessAnalyticsCubit>(),
        child: const AnalyticsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // The Lazavote Business hub — shown behind the Business account card.
    // Self-provides its cubit (see BusinessDashboardScreen.build).
    GetPage(
      name: AppRoutes.businessDashboard,
      page: () => const BusinessDashboardScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.sales,
      page: () => const SalesListScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.recordSale,
      page: () => const RecordSaleScreen(),
      transition: Transition.downToUp,
    ),

    // ================== Payroll Routes (Business) ==================
    GetPage(
      name: AppRoutes.payroll,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PayrollCubit>(),
        child: const PayrollHomeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.payrollEmployees,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PayrollCubit>(),
        child: const EmployeeListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.addEmployee,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PayrollCubit>(),
        child: const AddEmployeeScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.payRuns,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PayrollCubit>(),
        child: const PayRunListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.createPayRun,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PayrollCubit>(),
        child: const CreatePayRunScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.payRunDetails,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PayrollCubit>(),
        child: PayRunDetailsScreen(payRunId: Get.parameters['id'] ?? ''),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.paySlipDetails,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PayrollCubit>(),
        child: PaySlipDetailsScreen(paySlipId: Get.parameters['id'] ?? ''),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.payRunReceipt,
      page: () => const PayRunReceiptScreen(),
      transition: Transition.downToUp,
    ),

    // ================== Inventory Routes (Business) ==================
    GetPage(
      name: AppRoutes.inventory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InventoryCubit>(),
        child: const InventoryListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.addInventoryItem,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InventoryCubit>(),
        child: const AddInventoryItemScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.inventoryItemDetails,
      page: () {
        final item = Get.arguments as InventoryItemEntity;
        return BlocProvider(
          create: (_) => serviceLocator<InventoryCubit>(),
          child: InventoryItemDetailsScreen(item: item),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.editInventoryItem,
      page: () {
        final item = Get.arguments as InventoryItemEntity;
        return BlocProvider(
          create: (_) => serviceLocator<InventoryCubit>(),
          child: EditInventoryItemScreen(item: item),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // ================== Inventory Enhanced Routes (Business) ==================
    GetPage(
      name: AppRoutes.supplierList,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InventoryEnhancedCubit>(),
        child: const SupplierListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.purchaseOrders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InventoryEnhancedCubit>(),
        child: const PurchaseOrderListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.inventoryValuation,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InventoryEnhancedCubit>(),
        child: const InventoryValuationScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.expiryAlerts,
      page: () => BlocProvider(
        create: (_) => serviceLocator<InventoryEnhancedCubit>(),
        child: const ExpiryAlertsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // ================== Customer CRM Routes (Business) ==================
    GetPage(
      name: AppRoutes.customers,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CustomerCubit>(),
        child: const CustomerListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.addCustomer,
      page: () => BlocProvider(
        create: (_) => serviceLocator<CustomerCubit>(),
        child: const AddCustomerScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.customerDetails,
      page: () {
        final customer = Get.arguments as CustomerEntity;
        return BlocProvider(
          create: (_) => serviceLocator<CustomerCubit>(),
          child: CustomerDetailsScreen(customer: customer),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.editCustomer,
      page: () {
        final customer = Get.arguments as CustomerEntity;
        return BlocProvider(
          create: (_) => serviceLocator<CustomerCubit>(),
          child: EditCustomerScreen(customer: customer),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // ================== Expenses Routes (Business — Phase 5) ==================
    GetPage(
      name: AppRoutes.expenses,
      page: () => BlocProvider(
        create: (_) => serviceLocator<ExpenseCubit>(),
        child: const ExpensesListScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.addExpense,
      page: () => BlocProvider(
        create: (_) => serviceLocator<ExpenseCubit>(),
        child: const AddExpenseScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.expenseDetails,
      page: () {
        final expense = Get.arguments as ExpenseEntity;
        return BlocProvider(
          create: (_) => serviceLocator<ExpenseCubit>(),
          child: ExpenseDetailsScreen(expense: expense),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.editExpense,
      page: () {
        final expense = Get.arguments as ExpenseEntity;
        return BlocProvider(
          create: (_) => serviceLocator<ExpenseCubit>(),
          child: AddExpenseScreen(existing: expense),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // ================== Tax Management Routes (Business) ==================
    GetPage(
      name: AppRoutes.taxDashboard,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TaxCubit>(),
        child: const TaxDashboardScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.taxCalendar,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TaxCubit>(),
        child: const TaxCalendarScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.taxObligations,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TaxCubit>(),
        child: const TaxObligationsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.taxDocuments,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TaxCubit>(),
        child: const TaxDocumentsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.vatSchedule,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TaxCubit>(),
        child: const VATScheduleScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.recordVat,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TaxCubit>(),
        child: const RecordVATScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      // WHTScheduleScreen owns its own TaxCubit (see its initState), so it is
      // NOT wrapped in a BlocProvider here.
      name: AppRoutes.whtSchedule,
      page: () => const WHTScheduleScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.recordWht,
      page: () => BlocProvider(
        create: (_) => serviceLocator<TaxCubit>(),
        child: const RecordWHTScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // ================== Move Money Routes ==================
    // Standalone LazerBeam landing page — the same screen the bottom-nav
    // hosts, registered as a route so Beam receipts can return to it
    // (receipt 'backRoute'). Mirrors the provider set in screen.dart.
    GetPage(
      name: AppRoutes.moveMoney,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider.value(
            value: serviceLocator<OpenBankingCubit>(),
          ),
          BlocProvider(
            create: (_) => serviceLocator<MoveMoneyCubit>(),
          ),
          BlocProvider.value(
            value: serviceLocator<MandateCubit>(),
          ),
          BlocProvider(
            create: (_) => serviceLocator<WalletTransferCubit>(),
          ),
          BlocProvider(
            create: (_) => serviceLocator<AccountCardsSummaryCubit>(),
          ),
        ],
        child: const MoveMoneyDashboardScreen(),
      ),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.moveMoneyTransfer,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider.value(
            value: serviceLocator<OpenBankingCubit>(),
          ),
          BlocProvider(
            create: (_) => serviceLocator<MoveMoneyCubit>(),
          ),
          BlocProvider.value(
            value: serviceLocator<MandateCubit>(),
          ),
        ],
        child: const MoveTransferFlowScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.moveMoneyHistory,
      page: () => BlocProvider(
        create: (_) => serviceLocator<MoveMoneyCubit>(),
        child: const MoveHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.moveMoneyReceipt,
      page: () => const MoveTransferReceiptScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.moveMoneyDetail,
      page: () => BlocProvider(
        create: (_) => serviceLocator<MoveMoneyCubit>(),
        child: const MoveTransferDetailScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.walletTransfer,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<WalletTransferCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
        ],
        child: const WalletTransferFlowScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.walletTransferReceipt,
      page: () => const WalletTransferReceiptScreen(),
      transition: Transition.zoom,
    ),
    GetPage(
      name: AppRoutes.walletTransferHistory,
      page: () => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => serviceLocator<WalletTransferCubit>()),
          BlocProvider(
              create: (_) => serviceLocator<AccountCardsSummaryCubit>()),
        ],
        child: const WalletHistoryScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // Channel Management Routes
    GetPage(
      name: AppRoutes.channelManagement,
      page: () => BlocProvider(
        create: (context) => serviceLocator<ChannelManagementCubit>(),
        child: const ChannelManagementScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.channelActivation,
      page: () {
        final channelType = Get.arguments as String;
        return ChannelActivationScreen(channelType: channelType);
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.channelPinSetup,
      page: () {
        final args = Get.arguments as Map<String, dynamic>;
        return ChannelPinSetupScreen(
          channelType: args['channelType'] as String,
          isChange: args['isChange'] as bool? ?? false,
        );
      },
      transition: Transition.rightToLeft,
    ),

    // P2P Chat Routes
    GetPage(
      name: AppRoutes.financialConnections,
      page: () => BlocProvider.value(
        value: serviceLocator<P2PConversationsCubit>(),
        child: const FinancialConnectionsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.p2pChat,
      page: () {
        final authCubit = serviceLocator<AuthenticationCubit>();
        final currentUserId = switch (authCubit.state) {
          AuthenticationAuthenticated s => s.profile.userId,
          AuthenticationSuccess s => s.profile.userId,
          _ => '',
        };
        // Extract current user's name for backend caching (so the other user sees our name)
        final currentUserName = switch (authCubit.state) {
          AuthenticationAuthenticated s =>
            '${s.profile.user.firstName} ${s.profile.user.lastName}'.trim(),
          AuthenticationSuccess s =>
            '${s.profile.user.firstName} ${s.profile.user.lastName}'.trim(),
          _ => '',
        };
        return BlocProvider(
          create: (_) => P2PChatCubit(
            repository: serviceLocator(),
            wsService: serviceLocator<P2PChatWebSocketService>(),
            secureStorage: serviceLocator<SecureStorageService>(),
            accountsClient: serviceLocator<AccountsGrpcClient>(),
            accountManager: serviceLocator<AccountManager>(),
            localeManager: serviceLocator<LocaleManager>(),
            currentUserId: currentUserId,
          )..initializeChat(
              (Get.arguments as Map<String, dynamic>?)?['otherUserId'] ?? '',
              otherUserName:
                  (Get.arguments as Map<String, dynamic>?)?['otherUserName'],
              otherUserAvatar:
                  (Get.arguments as Map<String, dynamic>?)?['otherUserAvatar'],
              myName: currentUserName.isNotEmpty ? currentUserName : null,
              isSavedRecipient: (Get.arguments
                      as Map<String, dynamic>?)?['isSavedRecipient'] ==
                  true,
              currentUserId: currentUserId,
            ),
          child: const P2PChatPage(),
        );
      },
      transition: Transition.rightToLeft,
    ),

    // Debug Routes (Remove before production)
    GetPage(
      name: AppRoutes.debugSettings,
      page: () => const DebugSettingsScreen(),
      transition: Transition.rightToLeft,
    ),

    // ── Plan My Day: Gmail / email integration ──────────────────────────
    // Each page mounts a fresh EmailCubit. Deeper screens (thread/drafts/
    // settings) are usually pushed with a BlocProvider.value from the inbox so
    // the cubit is shared; these GetPages are the standalone entry points.
    GetPage(
      name: AppRoutes.emailInbox,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EmailCubit>(),
        child: const EmailInboxScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.emailThread,
      page: () {
        final args = Get.arguments;
        final gmailMessageId = args is Map<String, dynamic>
            ? (args['gmailMessageId'] ?? '').toString()
            : (args?.toString() ?? '');
        return BlocProvider(
          create: (_) => serviceLocator<EmailCubit>(),
          child: EmailThreadScreen(gmailMessageId: gmailMessageId),
        );
      },
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.emailDrafts,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EmailCubit>(),
        child: const EmailDraftsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.emailSettings,
      page: () => BlocProvider(
        create: (_) => serviceLocator<EmailCubit>(),
        child: const EmailSettingsScreen(),
      ),
      transition: Transition.rightToLeft,
    ),

    // ---- Notification destinations -------------------------------------
    // These three were only ever reachable as widget pushes, which left them
    // with no name a deep link, an email link or an in-app feed row could
    // address. Naming them lets NotificationRouteResolver treat them like any
    // other destination instead of needing a special case.
    GetPage(
      name: AppRoutes.adminAlerts,
      page: () => const AdminAlertsScreen(),
      transition: Transition.rightToLeft,
    ),
    GetPage(
      name: AppRoutes.planReminders,
      page: () => BlocProvider(
        create: (_) => serviceLocator<PlanMyDayCubit>()..loadReminders(),
        child: const ReminderManagementScreen(),
      ),
      transition: Transition.rightToLeft,
    ),
    // The landing for a notification whose type this build does not recognise
    // (an older app meeting a newer server). The user still reads the message
    // rather than being dropped on the dashboard wondering what buzzed.
    GetPage(
      name: AppRoutes.notificationsFeed,
      page: () => const NotificationScreen(),
      transition: Transition.rightToLeft,
    ),
  ];
}
