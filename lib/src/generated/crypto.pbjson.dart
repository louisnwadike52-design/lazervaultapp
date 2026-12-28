// This is a generated file - do not edit.
//
// Generated from crypto.proto.

// @dart = 3.3

// ignore_for_file: annotate_overrides, camel_case_types, comment_references
// ignore_for_file: constant_identifier_names
// ignore_for_file: curly_braces_in_flow_control_structures
// ignore_for_file: deprecated_member_use_from_same_package, library_prefixes
// ignore_for_file: non_constant_identifier_names, unused_import

import 'dart:convert' as $convert;
import 'dart:core' as $core;
import 'dart:typed_data' as $typed_data;

@$core.Deprecated('Use cryptoPriceChangeTimeframeDescriptor instead')
const CryptoPriceChangeTimeframe$json = {
  '1': 'CryptoPriceChangeTimeframe',
  '2': [
    {'1': 'CRYPTO_PRICE_CHANGE_TIMEFRAME_UNSPECIFIED', '2': 0},
    {'1': 'CRYPTO_PRICE_CHANGE_TIMEFRAME_1H', '2': 1},
    {'1': 'CRYPTO_PRICE_CHANGE_TIMEFRAME_24H', '2': 2},
    {'1': 'CRYPTO_PRICE_CHANGE_TIMEFRAME_7D', '2': 3},
    {'1': 'CRYPTO_PRICE_CHANGE_TIMEFRAME_30D', '2': 4},
    {'1': 'CRYPTO_PRICE_CHANGE_TIMEFRAME_1Y', '2': 5},
  ],
};

/// Descriptor for `CryptoPriceChangeTimeframe`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List cryptoPriceChangeTimeframeDescriptor = $convert.base64Decode(
    'ChpDcnlwdG9QcmljZUNoYW5nZVRpbWVmcmFtZRItCilDUllQVE9fUFJJQ0VfQ0hBTkdFX1RJTU'
    'VGUkFNRV9VTlNQRUNJRklFRBAAEiQKIENSWVBUT19QUklDRV9DSEFOR0VfVElNRUZSQU1FXzFI'
    'EAESJQohQ1JZUFRPX1BSSUNFX0NIQU5HRV9USU1FRlJBTUVfMjRIEAISJAogQ1JZUFRPX1BSSU'
    'NFX0NIQU5HRV9USU1FRlJBTUVfN0QQAxIlCiFDUllQVE9fUFJJQ0VfQ0hBTkdFX1RJTUVGUkFN'
    'RV8zMEQQBBIkCiBDUllQVE9fUFJJQ0VfQ0hBTkdFX1RJTUVGUkFNRV8xWRAF');

@$core.Deprecated('Use cryptoHistoryRangeDescriptor instead')
const CryptoHistoryRange$json = {
  '1': 'CryptoHistoryRange',
  '2': [
    {'1': 'CRYPTO_HISTORY_RANGE_UNSPECIFIED', '2': 0},
    {'1': 'CRYPTO_HISTORY_RANGE_1D', '2': 1},
    {'1': 'CRYPTO_HISTORY_RANGE_7D', '2': 2},
    {'1': 'CRYPTO_HISTORY_RANGE_30D', '2': 3},
    {'1': 'CRYPTO_HISTORY_RANGE_90D', '2': 4},
    {'1': 'CRYPTO_HISTORY_RANGE_1Y', '2': 5},
    {'1': 'CRYPTO_HISTORY_RANGE_ALL', '2': 6},
  ],
};

/// Descriptor for `CryptoHistoryRange`. Decode as a `google.protobuf.EnumDescriptorProto`.
final $typed_data.Uint8List cryptoHistoryRangeDescriptor = $convert.base64Decode(
    'ChJDcnlwdG9IaXN0b3J5UmFuZ2USJAogQ1JZUFRPX0hJU1RPUllfUkFOR0VfVU5TUEVDSUZJRU'
    'QQABIbChdDUllQVE9fSElTVE9SWV9SQU5HRV8xRBABEhsKF0NSWVBUT19ISVNUT1JZX1JBTkdF'
    'XzdEEAISHAoYQ1JZUFRPX0hJU1RPUllfUkFOR0VfMzBEEAMSHAoYQ1JZUFRPX0hJU1RPUllfUk'
    'FOR0VfOTBEEAQSGwoXQ1JZUFRPX0hJU1RPUllfUkFOR0VfMVkQBRIcChhDUllQVE9fSElTVE9S'
    'WV9SQU5HRV9BTEwQBg==');

@$core.Deprecated('Use cryptoMessageDescriptor instead')
const CryptoMessage$json = {
  '1': 'CryptoMessage',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'symbol', '3': 2, '4': 1, '5': 9, '10': 'symbol'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'image', '3': 4, '4': 1, '5': 9, '10': 'image'},
    {'1': 'current_price', '3': 5, '4': 1, '5': 1, '10': 'currentPrice'},
    {'1': 'market_cap', '3': 6, '4': 1, '5': 4, '10': 'marketCap'},
    {'1': 'market_cap_rank', '3': 7, '4': 1, '5': 5, '10': 'marketCapRank'},
    {'1': 'total_volume', '3': 8, '4': 1, '5': 4, '10': 'totalVolume'},
    {'1': 'high_24h', '3': 9, '4': 1, '5': 1, '10': 'high24h'},
    {'1': 'low_24h', '3': 10, '4': 1, '5': 1, '10': 'low24h'},
    {'1': 'price_change_24h', '3': 11, '4': 1, '5': 1, '10': 'priceChange24h'},
    {
      '1': 'price_change_percentage_24h',
      '3': 12,
      '4': 1,
      '5': 1,
      '10': 'priceChangePercentage24h'
    },
    {
      '1': 'price_change_percentage_7d',
      '3': 13,
      '4': 1,
      '5': 1,
      '10': 'priceChangePercentage7d'
    },
    {
      '1': 'price_change_percentage_30d',
      '3': 14,
      '4': 1,
      '5': 1,
      '10': 'priceChangePercentage30d'
    },
    {
      '1': 'price_change_percentage_1y',
      '3': 15,
      '4': 1,
      '5': 1,
      '10': 'priceChangePercentage1y'
    },
    {
      '1': 'circulating_supply',
      '3': 16,
      '4': 1,
      '5': 1,
      '10': 'circulatingSupply'
    },
    {'1': 'total_supply', '3': 17, '4': 1, '5': 1, '10': 'totalSupply'},
    {'1': 'max_supply', '3': 18, '4': 1, '5': 1, '10': 'maxSupply'},
    {'1': 'ath', '3': 19, '4': 1, '5': 1, '10': 'ath'},
    {
      '1': 'ath_change_percentage',
      '3': 20,
      '4': 1,
      '5': 1,
      '10': 'athChangePercentage'
    },
    {
      '1': 'ath_date',
      '3': 21,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'athDate'
    },
    {'1': 'atl', '3': 22, '4': 1, '5': 1, '10': 'atl'},
    {
      '1': 'atl_change_percentage',
      '3': 23,
      '4': 1,
      '5': 1,
      '10': 'atlChangePercentage'
    },
    {
      '1': 'atl_date',
      '3': 24,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'atlDate'
    },
    {
      '1': 'last_updated',
      '3': 25,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'lastUpdated'
    },
    {
      '1': 'price_history',
      '3': 26,
      '4': 3,
      '5': 11,
      '6': '.pb.PricePoint',
      '10': 'priceHistory'
    },
    {'1': 'description', '3': 27, '4': 1, '5': 9, '10': 'description'},
    {'1': 'categories', '3': 28, '4': 3, '5': 9, '10': 'categories'},
    {
      '1': 'links',
      '3': 29,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoMessage.LinksEntry',
      '10': 'links'
    },
    {
      '1': 'fully_diluted_valuation',
      '3': 30,
      '4': 1,
      '5': 1,
      '10': 'fullyDilutedValuation'
    },
    {
      '1': 'market_cap_change_24h',
      '3': 31,
      '4': 1,
      '5': 1,
      '10': 'marketCapChange24h'
    },
    {
      '1': 'market_cap_change_percentage_24h',
      '3': 32,
      '4': 1,
      '5': 1,
      '10': 'marketCapChangePercentage24h'
    },
    {'1': 'has_local_direct', '3': 33, '4': 1, '5': 8, '10': 'hasLocalDirect'},
  ],
  '3': [CryptoMessage_LinksEntry$json],
};

@$core.Deprecated('Use cryptoMessageDescriptor instead')
const CryptoMessage_LinksEntry$json = {
  '1': 'LinksEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `CryptoMessage`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cryptoMessageDescriptor = $convert.base64Decode(
    'Cg1DcnlwdG9NZXNzYWdlEg4KAmlkGAEgASgJUgJpZBIWCgZzeW1ib2wYAiABKAlSBnN5bWJvbB'
    'ISCgRuYW1lGAMgASgJUgRuYW1lEhQKBWltYWdlGAQgASgJUgVpbWFnZRIjCg1jdXJyZW50X3By'
    'aWNlGAUgASgBUgxjdXJyZW50UHJpY2USHQoKbWFya2V0X2NhcBgGIAEoBFIJbWFya2V0Q2FwEi'
    'YKD21hcmtldF9jYXBfcmFuaxgHIAEoBVINbWFya2V0Q2FwUmFuaxIhCgx0b3RhbF92b2x1bWUY'
    'CCABKARSC3RvdGFsVm9sdW1lEhkKCGhpZ2hfMjRoGAkgASgBUgdoaWdoMjRoEhcKB2xvd18yNG'
    'gYCiABKAFSBmxvdzI0aBIoChBwcmljZV9jaGFuZ2VfMjRoGAsgASgBUg5wcmljZUNoYW5nZTI0'
    'aBI9ChtwcmljZV9jaGFuZ2VfcGVyY2VudGFnZV8yNGgYDCABKAFSGHByaWNlQ2hhbmdlUGVyY2'
    'VudGFnZTI0aBI7ChpwcmljZV9jaGFuZ2VfcGVyY2VudGFnZV83ZBgNIAEoAVIXcHJpY2VDaGFu'
    'Z2VQZXJjZW50YWdlN2QSPQobcHJpY2VfY2hhbmdlX3BlcmNlbnRhZ2VfMzBkGA4gASgBUhhwcm'
    'ljZUNoYW5nZVBlcmNlbnRhZ2UzMGQSOwoacHJpY2VfY2hhbmdlX3BlcmNlbnRhZ2VfMXkYDyAB'
    'KAFSF3ByaWNlQ2hhbmdlUGVyY2VudGFnZTF5Ei0KEmNpcmN1bGF0aW5nX3N1cHBseRgQIAEoAV'
    'IRY2lyY3VsYXRpbmdTdXBwbHkSIQoMdG90YWxfc3VwcGx5GBEgASgBUgt0b3RhbFN1cHBseRId'
    'CgptYXhfc3VwcGx5GBIgASgBUgltYXhTdXBwbHkSEAoDYXRoGBMgASgBUgNhdGgSMgoVYXRoX2'
    'NoYW5nZV9wZXJjZW50YWdlGBQgASgBUhNhdGhDaGFuZ2VQZXJjZW50YWdlEjUKCGF0aF9kYXRl'
    'GBUgASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcFIHYXRoRGF0ZRIQCgNhdGwYFiABKA'
    'FSA2F0bBIyChVhdGxfY2hhbmdlX3BlcmNlbnRhZ2UYFyABKAFSE2F0bENoYW5nZVBlcmNlbnRh'
    'Z2USNQoIYXRsX2RhdGUYGCABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgdhdGxEYX'
    'RlEj0KDGxhc3RfdXBkYXRlZBgZIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSC2xh'
    'c3RVcGRhdGVkEjMKDXByaWNlX2hpc3RvcnkYGiADKAsyDi5wYi5QcmljZVBvaW50UgxwcmljZU'
    'hpc3RvcnkSIAoLZGVzY3JpcHRpb24YGyABKAlSC2Rlc2NyaXB0aW9uEh4KCmNhdGVnb3JpZXMY'
    'HCADKAlSCmNhdGVnb3JpZXMSMgoFbGlua3MYHSADKAsyHC5wYi5DcnlwdG9NZXNzYWdlLkxpbm'
    'tzRW50cnlSBWxpbmtzEjYKF2Z1bGx5X2RpbHV0ZWRfdmFsdWF0aW9uGB4gASgBUhVmdWxseURp'
    'bHV0ZWRWYWx1YXRpb24SMQoVbWFya2V0X2NhcF9jaGFuZ2VfMjRoGB8gASgBUhJtYXJrZXRDYX'
    'BDaGFuZ2UyNGgSRgogbWFya2V0X2NhcF9jaGFuZ2VfcGVyY2VudGFnZV8yNGgYICABKAFSHG1h'
    'cmtldENhcENoYW5nZVBlcmNlbnRhZ2UyNGgSKAoQaGFzX2xvY2FsX2RpcmVjdBghIAEoCFIOaG'
    'FzTG9jYWxEaXJlY3QaOAoKTGlua3NFbnRyeRIQCgNrZXkYASABKAlSA2tleRIUCgV2YWx1ZRgC'
    'IAEoCVIFdmFsdWU6AjgB');

@$core.Deprecated('Use pricePointDescriptor instead')
const PricePoint$json = {
  '1': 'PricePoint',
  '2': [
    {
      '1': 'timestamp',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'timestamp'
    },
    {'1': 'price', '3': 2, '4': 1, '5': 1, '10': 'price'},
    {'1': 'volume', '3': 3, '4': 1, '5': 1, '10': 'volume'},
    {'1': 'market_cap', '3': 4, '4': 1, '5': 1, '10': 'marketCap'},
    {'1': 'open', '3': 5, '4': 1, '5': 1, '10': 'open'},
    {'1': 'high', '3': 6, '4': 1, '5': 1, '10': 'high'},
    {'1': 'low', '3': 7, '4': 1, '5': 1, '10': 'low'},
    {'1': 'close', '3': 8, '4': 1, '5': 1, '10': 'close'},
  ],
};

/// Descriptor for `PricePoint`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List pricePointDescriptor = $convert.base64Decode(
    'CgpQcmljZVBvaW50EjgKCXRpbWVzdGFtcBgBIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3'
    'RhbXBSCXRpbWVzdGFtcBIUCgVwcmljZRgCIAEoAVIFcHJpY2USFgoGdm9sdW1lGAMgASgBUgZ2'
    'b2x1bWUSHQoKbWFya2V0X2NhcBgEIAEoAVIJbWFya2V0Q2FwEhIKBG9wZW4YBSABKAFSBG9wZW'
    '4SEgoEaGlnaBgGIAEoAVIEaGlnaBIQCgNsb3cYByABKAFSA2xvdxIUCgVjbG9zZRgIIAEoAVIF'
    'Y2xvc2U=');

@$core.Deprecated('Use getCryptosRequestDescriptor instead')
const GetCryptosRequest$json = {
  '1': 'GetCryptosRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 2, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'vs_currency', '3': 3, '4': 1, '5': 9, '10': 'vsCurrency'},
    {'1': 'order', '3': 4, '4': 1, '5': 9, '10': 'order'},
    {'1': 'ids', '3': 5, '4': 3, '5': 9, '10': 'ids'},
    {'1': 'category', '3': 6, '4': 1, '5': 9, '10': 'category'},
  ],
};

/// Descriptor for `GetCryptosRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptosRequestDescriptor = $convert.base64Decode(
    'ChFHZXRDcnlwdG9zUmVxdWVzdBISCgRwYWdlGAEgASgFUgRwYWdlEhkKCHBlcl9wYWdlGAIgAS'
    'gFUgdwZXJQYWdlEh8KC3ZzX2N1cnJlbmN5GAMgASgJUgp2c0N1cnJlbmN5EhQKBW9yZGVyGAQg'
    'ASgJUgVvcmRlchIQCgNpZHMYBSADKAlSA2lkcxIaCghjYXRlZ29yeRgGIAEoCVIIY2F0ZWdvcn'
    'k=');

@$core.Deprecated('Use getCryptosResponseDescriptor instead')
const GetCryptosResponse$json = {
  '1': 'GetCryptosResponse',
  '2': [
    {
      '1': 'cryptos',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoMessage',
      '10': 'cryptos'
    },
    {
      '1': 'pagination',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pb.CryptoPaginationInfo',
      '10': 'pagination'
    },
  ],
};

/// Descriptor for `GetCryptosResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptosResponseDescriptor = $convert.base64Decode(
    'ChJHZXRDcnlwdG9zUmVzcG9uc2USKwoHY3J5cHRvcxgBIAMoCzIRLnBiLkNyeXB0b01lc3NhZ2'
    'VSB2NyeXB0b3MSOAoKcGFnaW5hdGlvbhgCIAEoCzIYLnBiLkNyeXB0b1BhZ2luYXRpb25JbmZv'
    'UgpwYWdpbmF0aW9u');

@$core.Deprecated('Use getCryptoByIdRequestDescriptor instead')
const GetCryptoByIdRequest$json = {
  '1': 'GetCryptoByIdRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'include_market_data',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'includeMarketData'
    },
    {
      '1': 'include_community_data',
      '3': 3,
      '4': 1,
      '5': 8,
      '10': 'includeCommunityData'
    },
    {
      '1': 'include_developer_data',
      '3': 4,
      '4': 1,
      '5': 8,
      '10': 'includeDeveloperData'
    },
    {'1': 'vs_currency', '3': 5, '4': 1, '5': 9, '10': 'vsCurrency'},
  ],
};

/// Descriptor for `GetCryptoByIdRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoByIdRequestDescriptor = $convert.base64Decode(
    'ChRHZXRDcnlwdG9CeUlkUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSLgoTaW5jbHVkZV9tYXJrZX'
    'RfZGF0YRgCIAEoCFIRaW5jbHVkZU1hcmtldERhdGESNAoWaW5jbHVkZV9jb21tdW5pdHlfZGF0'
    'YRgDIAEoCFIUaW5jbHVkZUNvbW11bml0eURhdGESNAoWaW5jbHVkZV9kZXZlbG9wZXJfZGF0YR'
    'gEIAEoCFIUaW5jbHVkZURldmVsb3BlckRhdGESHwoLdnNfY3VycmVuY3kYBSABKAlSCnZzQ3Vy'
    'cmVuY3k=');

@$core.Deprecated('Use getCryptoByIdResponseDescriptor instead')
const GetCryptoByIdResponse$json = {
  '1': 'GetCryptoByIdResponse',
  '2': [
    {
      '1': 'crypto',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.CryptoMessage',
      '10': 'crypto'
    },
  ],
};

/// Descriptor for `GetCryptoByIdResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoByIdResponseDescriptor = $convert.base64Decode(
    'ChVHZXRDcnlwdG9CeUlkUmVzcG9uc2USKQoGY3J5cHRvGAEgASgLMhEucGIuQ3J5cHRvTWVzc2'
    'FnZVIGY3J5cHRv');

@$core.Deprecated('Use searchCryptosRequestDescriptor instead')
const SearchCryptosRequest$json = {
  '1': 'SearchCryptosRequest',
  '2': [
    {'1': 'query', '3': 1, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `SearchCryptosRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchCryptosRequestDescriptor =
    $convert.base64Decode(
        'ChRTZWFyY2hDcnlwdG9zUmVxdWVzdBIUCgVxdWVyeRgBIAEoCVIFcXVlcnk=');

@$core.Deprecated('Use searchCryptosResponseDescriptor instead')
const SearchCryptosResponse$json = {
  '1': 'SearchCryptosResponse',
  '2': [
    {
      '1': 'cryptos',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoMessage',
      '10': 'cryptos'
    },
  ],
};

/// Descriptor for `SearchCryptosResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List searchCryptosResponseDescriptor = $convert.base64Decode(
    'ChVTZWFyY2hDcnlwdG9zUmVzcG9uc2USKwoHY3J5cHRvcxgBIAMoCzIRLnBiLkNyeXB0b01lc3'
    'NhZ2VSB2NyeXB0b3M=');

@$core.Deprecated('Use getCryptoPriceHistoryRequestDescriptor instead')
const GetCryptoPriceHistoryRequest$json = {
  '1': 'GetCryptoPriceHistoryRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'range', '3': 2, '4': 1, '5': 9, '10': 'range'},
    {'1': 'vs_currency', '3': 3, '4': 1, '5': 9, '10': 'vsCurrency'},
    {'1': 'interval', '3': 4, '4': 1, '5': 5, '10': 'interval'},
  ],
};

/// Descriptor for `GetCryptoPriceHistoryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoPriceHistoryRequestDescriptor =
    $convert.base64Decode(
        'ChxHZXRDcnlwdG9QcmljZUhpc3RvcnlSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZBIUCgVyYW5nZR'
        'gCIAEoCVIFcmFuZ2USHwoLdnNfY3VycmVuY3kYAyABKAlSCnZzQ3VycmVuY3kSGgoIaW50ZXJ2'
        'YWwYBCABKAVSCGludGVydmFs');

@$core.Deprecated('Use getCryptoPriceHistoryResponseDescriptor instead')
const GetCryptoPriceHistoryResponse$json = {
  '1': 'GetCryptoPriceHistoryResponse',
  '2': [
    {
      '1': 'price_history',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.PricePoint',
      '10': 'priceHistory'
    },
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'range', '3': 3, '4': 1, '5': 9, '10': 'range'},
  ],
};

/// Descriptor for `GetCryptoPriceHistoryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoPriceHistoryResponseDescriptor =
    $convert.base64Decode(
        'Ch1HZXRDcnlwdG9QcmljZUhpc3RvcnlSZXNwb25zZRIzCg1wcmljZV9oaXN0b3J5GAEgAygLMg'
        '4ucGIuUHJpY2VQb2ludFIMcHJpY2VIaXN0b3J5EhsKCWNyeXB0b19pZBgCIAEoCVIIY3J5cHRv'
        'SWQSFAoFcmFuZ2UYAyABKAlSBXJhbmdl');

@$core.Deprecated('Use getTrendingCryptosRequestDescriptor instead')
const GetTrendingCryptosRequest$json = {
  '1': 'GetTrendingCryptosRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `GetTrendingCryptosRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTrendingCryptosRequestDescriptor =
    $convert.base64Decode(
        'ChlHZXRUcmVuZGluZ0NyeXB0b3NSZXF1ZXN0EhQKBWxpbWl0GAEgASgFUgVsaW1pdA==');

@$core.Deprecated('Use getTrendingCryptosResponseDescriptor instead')
const GetTrendingCryptosResponse$json = {
  '1': 'GetTrendingCryptosResponse',
  '2': [
    {
      '1': 'cryptos',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoMessage',
      '10': 'cryptos'
    },
  ],
};

/// Descriptor for `GetTrendingCryptosResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTrendingCryptosResponseDescriptor =
    $convert.base64Decode(
        'ChpHZXRUcmVuZGluZ0NyeXB0b3NSZXNwb25zZRIrCgdjcnlwdG9zGAEgAygLMhEucGIuQ3J5cH'
        'RvTWVzc2FnZVIHY3J5cHRvcw==');

@$core.Deprecated('Use getTopCryptosRequestDescriptor instead')
const GetTopCryptosRequest$json = {
  '1': 'GetTopCryptosRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'vs_currency', '3': 2, '4': 1, '5': 9, '10': 'vsCurrency'},
  ],
};

/// Descriptor for `GetTopCryptosRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTopCryptosRequestDescriptor = $convert.base64Decode(
    'ChRHZXRUb3BDcnlwdG9zUmVxdWVzdBIUCgVsaW1pdBgBIAEoBVIFbGltaXQSHwoLdnNfY3Vycm'
    'VuY3kYAiABKAlSCnZzQ3VycmVuY3k=');

@$core.Deprecated('Use getTopCryptosResponseDescriptor instead')
const GetTopCryptosResponse$json = {
  '1': 'GetTopCryptosResponse',
  '2': [
    {
      '1': 'cryptos',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoMessage',
      '10': 'cryptos'
    },
  ],
};

/// Descriptor for `GetTopCryptosResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTopCryptosResponseDescriptor = $convert.base64Decode(
    'ChVHZXRUb3BDcnlwdG9zUmVzcG9uc2USKwoHY3J5cHRvcxgBIAMoCzIRLnBiLkNyeXB0b01lc3'
    'NhZ2VSB2NyeXB0b3M=');

@$core.Deprecated('Use getMarketChartRequestDescriptor instead')
const GetMarketChartRequest$json = {
  '1': 'GetMarketChartRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'vs_currency', '3': 2, '4': 1, '5': 9, '10': 'vsCurrency'},
    {'1': 'days', '3': 3, '4': 1, '5': 5, '10': 'days'},
    {'1': 'interval', '3': 4, '4': 1, '5': 9, '10': 'interval'},
  ],
};

/// Descriptor for `GetMarketChartRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMarketChartRequestDescriptor = $convert.base64Decode(
    'ChVHZXRNYXJrZXRDaGFydFJlcXVlc3QSDgoCaWQYASABKAlSAmlkEh8KC3ZzX2N1cnJlbmN5GA'
    'IgASgJUgp2c0N1cnJlbmN5EhIKBGRheXMYAyABKAVSBGRheXMSGgoIaW50ZXJ2YWwYBCABKAlS'
    'CGludGVydmFs');

@$core.Deprecated('Use getMarketChartResponseDescriptor instead')
const GetMarketChartResponse$json = {
  '1': 'GetMarketChartResponse',
  '2': [
    {
      '1': 'prices',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.PricePoint',
      '10': 'prices'
    },
    {
      '1': 'market_caps',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pb.PricePoint',
      '10': 'marketCaps'
    },
    {
      '1': 'total_volumes',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pb.PricePoint',
      '10': 'totalVolumes'
    },
  ],
};

/// Descriptor for `GetMarketChartResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getMarketChartResponseDescriptor = $convert.base64Decode(
    'ChZHZXRNYXJrZXRDaGFydFJlc3BvbnNlEiYKBnByaWNlcxgBIAMoCzIOLnBiLlByaWNlUG9pbn'
    'RSBnByaWNlcxIvCgttYXJrZXRfY2FwcxgCIAMoCzIOLnBiLlByaWNlUG9pbnRSCm1hcmtldENh'
    'cHMSMwoNdG90YWxfdm9sdW1lcxgDIAMoCzIOLnBiLlByaWNlUG9pbnRSDHRvdGFsVm9sdW1lcw'
    '==');

@$core.Deprecated('Use getGlobalMarketDataRequestDescriptor instead')
const GetGlobalMarketDataRequest$json = {
  '1': 'GetGlobalMarketDataRequest',
};

/// Descriptor for `GetGlobalMarketDataRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getGlobalMarketDataRequestDescriptor =
    $convert.base64Decode('ChpHZXRHbG9iYWxNYXJrZXREYXRhUmVxdWVzdA==');

@$core.Deprecated('Use getGlobalMarketDataResponseDescriptor instead')
const GetGlobalMarketDataResponse$json = {
  '1': 'GetGlobalMarketDataResponse',
  '2': [
    {'1': 'total_market_cap', '3': 1, '4': 1, '5': 1, '10': 'totalMarketCap'},
    {'1': 'total_volume_24h', '3': 2, '4': 1, '5': 1, '10': 'totalVolume24h'},
    {
      '1': 'market_cap_percentage_btc',
      '3': 3,
      '4': 1,
      '5': 1,
      '10': 'marketCapPercentageBtc'
    },
    {
      '1': 'market_cap_percentage_eth',
      '3': 4,
      '4': 1,
      '5': 1,
      '10': 'marketCapPercentageEth'
    },
    {
      '1': 'active_cryptocurrencies',
      '3': 5,
      '4': 1,
      '5': 5,
      '10': 'activeCryptocurrencies'
    },
    {'1': 'markets', '3': 6, '4': 1, '5': 5, '10': 'markets'},
    {
      '1': 'updated_at',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'updatedAt'
    },
    {'1': 'disclosure_url', '3': 8, '4': 1, '5': 9, '10': 'disclosureUrl'},
    {'1': 'learn_more_url', '3': 9, '4': 1, '5': 9, '10': 'learnMoreUrl'},
  ],
};

/// Descriptor for `GetGlobalMarketDataResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getGlobalMarketDataResponseDescriptor = $convert.base64Decode(
    'ChtHZXRHbG9iYWxNYXJrZXREYXRhUmVzcG9uc2USKAoQdG90YWxfbWFya2V0X2NhcBgBIAEoAV'
    'IOdG90YWxNYXJrZXRDYXASKAoQdG90YWxfdm9sdW1lXzI0aBgCIAEoAVIOdG90YWxWb2x1bWUy'
    'NGgSOQoZbWFya2V0X2NhcF9wZXJjZW50YWdlX2J0YxgDIAEoAVIWbWFya2V0Q2FwUGVyY2VudG'
    'FnZUJ0YxI5ChltYXJrZXRfY2FwX3BlcmNlbnRhZ2VfZXRoGAQgASgBUhZtYXJrZXRDYXBQZXJj'
    'ZW50YWdlRXRoEjcKF2FjdGl2ZV9jcnlwdG9jdXJyZW5jaWVzGAUgASgFUhZhY3RpdmVDcnlwdG'
    '9jdXJyZW5jaWVzEhgKB21hcmtldHMYBiABKAVSB21hcmtldHMSOQoKdXBkYXRlZF9hdBgHIAEo'
    'CzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCXVwZGF0ZWRBdBIlCg5kaXNjbG9zdXJlX3'
    'VybBgIIAEoCVINZGlzY2xvc3VyZVVybBIkCg5sZWFybl9tb3JlX3VybBgJIAEoCVIMbGVhcm5N'
    'b3JlVXJs');

@$core.Deprecated('Use getCryptoFiatRateRequestDescriptor instead')
const GetCryptoFiatRateRequest$json = {
  '1': 'GetCryptoFiatRateRequest',
  '2': [
    {'1': 'crypto_id', '3': 1, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'fiat_currency', '3': 2, '4': 1, '5': 9, '10': 'fiatCurrency'},
  ],
};

/// Descriptor for `GetCryptoFiatRateRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoFiatRateRequestDescriptor =
    $convert.base64Decode(
        'ChhHZXRDcnlwdG9GaWF0UmF0ZVJlcXVlc3QSGwoJY3J5cHRvX2lkGAEgASgJUghjcnlwdG9JZB'
        'IjCg1maWF0X2N1cnJlbmN5GAIgASgJUgxmaWF0Q3VycmVuY3k=');

@$core.Deprecated('Use getCryptoFiatRateResponseDescriptor instead')
const GetCryptoFiatRateResponse$json = {
  '1': 'GetCryptoFiatRateResponse',
  '2': [
    {'1': 'crypto_id', '3': 1, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'fiat_currency', '3': 2, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'rate', '3': 3, '4': 1, '5': 1, '10': 'rate'},
    {'1': 'fee_percentage', '3': 4, '4': 1, '5': 1, '10': 'feePercentage'},
    {'1': 'spread', '3': 5, '4': 1, '5': 1, '10': 'spread'},
    {
      '1': 'valid_until',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'validUntil'
    },
  ],
};

/// Descriptor for `GetCryptoFiatRateResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoFiatRateResponseDescriptor = $convert.base64Decode(
    'ChlHZXRDcnlwdG9GaWF0UmF0ZVJlc3BvbnNlEhsKCWNyeXB0b19pZBgBIAEoCVIIY3J5cHRvSW'
    'QSIwoNZmlhdF9jdXJyZW5jeRgCIAEoCVIMZmlhdEN1cnJlbmN5EhIKBHJhdGUYAyABKAFSBHJh'
    'dGUSJQoOZmVlX3BlcmNlbnRhZ2UYBCABKAFSDWZlZVBlcmNlbnRhZ2USFgoGc3ByZWFkGAUgAS'
    'gBUgZzcHJlYWQSOwoLdmFsaWRfdW50aWwYBiABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0'
    'YW1wUgp2YWxpZFVudGls');

@$core.Deprecated('Use getCryptoHoldingsRequestDescriptor instead')
const GetCryptoHoldingsRequest$json = {
  '1': 'GetCryptoHoldingsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'units_only', '3': 2, '4': 1, '5': 8, '10': 'unitsOnly'},
  ],
};

/// Descriptor for `GetCryptoHoldingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoHoldingsRequestDescriptor =
    $convert.base64Decode(
        'ChhHZXRDcnlwdG9Ib2xkaW5nc1JlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEh0KCn'
        'VuaXRzX29ubHkYAiABKAhSCXVuaXRzT25seQ==');

@$core.Deprecated('Use getCryptoHoldingDescriptor instead')
const GetCryptoHolding$json = {
  '1': 'GetCryptoHolding',
  '2': [
    {'1': 'crypto_id', '3': 1, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'symbol', '3': 2, '4': 1, '5': 9, '10': 'symbol'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'balance', '3': 4, '4': 1, '5': 1, '10': 'balance'},
    {'1': 'fiat_value', '3': 5, '4': 1, '5': 1, '10': 'fiatValue'},
    {'1': 'fiat_currency', '3': 6, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {
      '1': 'acquired_at',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'acquiredAt'
    },
  ],
};

/// Descriptor for `GetCryptoHolding`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoHoldingDescriptor = $convert.base64Decode(
    'ChBHZXRDcnlwdG9Ib2xkaW5nEhsKCWNyeXB0b19pZBgBIAEoCVIIY3J5cHRvSWQSFgoGc3ltYm'
    '9sGAIgASgJUgZzeW1ib2wSEgoEbmFtZRgDIAEoCVIEbmFtZRIYCgdiYWxhbmNlGAQgASgBUgdi'
    'YWxhbmNlEh0KCmZpYXRfdmFsdWUYBSABKAFSCWZpYXRWYWx1ZRIjCg1maWF0X2N1cnJlbmN5GA'
    'YgASgJUgxmaWF0Q3VycmVuY3kSOwoLYWNxdWlyZWRfYXQYByABKAsyGi5nb29nbGUucHJvdG9i'
    'dWYuVGltZXN0YW1wUgphY3F1aXJlZEF0');

@$core.Deprecated('Use getCryptoHoldingsResponseDescriptor instead')
const GetCryptoHoldingsResponse$json = {
  '1': 'GetCryptoHoldingsResponse',
  '2': [
    {
      '1': 'holdings',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.GetCryptoHolding',
      '10': 'holdings'
    },
    {'1': 'total_fiat_value', '3': 2, '4': 1, '5': 1, '10': 'totalFiatValue'},
    {'1': 'fiat_currency', '3': 3, '4': 1, '5': 9, '10': 'fiatCurrency'},
  ],
};

/// Descriptor for `GetCryptoHoldingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoHoldingsResponseDescriptor = $convert.base64Decode(
    'ChlHZXRDcnlwdG9Ib2xkaW5nc1Jlc3BvbnNlEjAKCGhvbGRpbmdzGAEgAygLMhQucGIuR2V0Q3'
    'J5cHRvSG9sZGluZ1IIaG9sZGluZ3MSKAoQdG90YWxfZmlhdF92YWx1ZRgCIAEoAVIOdG90YWxG'
    'aWF0VmFsdWUSIwoNZmlhdF9jdXJyZW5jeRgDIAEoCVIMZmlhdEN1cnJlbmN5');

@$core.Deprecated('Use getCryptoTransactionsRequestDescriptor instead')
const GetCryptoTransactionsRequest$json = {
  '1': 'GetCryptoTransactionsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'offset', '3': 3, '4': 1, '5': 5, '10': 'offset'},
  ],
};

/// Descriptor for `GetCryptoTransactionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoTransactionsRequestDescriptor =
    $convert.base64Decode(
        'ChxHZXRDcnlwdG9UcmFuc2FjdGlvbnNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZB'
        'IUCgVsaW1pdBgCIAEoBVIFbGltaXQSFgoGb2Zmc2V0GAMgASgFUgZvZmZzZXQ=');

@$core.Deprecated('Use cryptoTransactionDescriptor instead')
const CryptoTransaction$json = {
  '1': 'CryptoTransaction',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'crypto_id', '3': 3, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'crypto_symbol', '3': 4, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'amount', '3': 5, '4': 1, '5': 1, '10': 'amount'},
    {'1': 'fiat_value', '3': 6, '4': 1, '5': 1, '10': 'fiatValue'},
    {'1': 'fiat_currency', '3': 7, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {
      '1': 'timestamp',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'timestamp'
    },
    {'1': 'status', '3': 9, '4': 1, '5': 9, '10': 'status'},
    {'1': 'fee', '3': 10, '4': 1, '5': 1, '10': 'fee'},
    {'1': 'exchange_rate', '3': 11, '4': 1, '5': 1, '10': 'exchangeRate'},
    {'1': 'reference', '3': 12, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'is_send_topup', '3': 13, '4': 1, '5': 8, '10': 'isSendTopup'},
  ],
};

/// Descriptor for `CryptoTransaction`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cryptoTransactionDescriptor = $convert.base64Decode(
    'ChFDcnlwdG9UcmFuc2FjdGlvbhIOCgJpZBgBIAEoCVICaWQSEgoEdHlwZRgCIAEoCVIEdHlwZR'
    'IbCgljcnlwdG9faWQYAyABKAlSCGNyeXB0b0lkEiMKDWNyeXB0b19zeW1ib2wYBCABKAlSDGNy'
    'eXB0b1N5bWJvbBIWCgZhbW91bnQYBSABKAFSBmFtb3VudBIdCgpmaWF0X3ZhbHVlGAYgASgBUg'
    'lmaWF0VmFsdWUSIwoNZmlhdF9jdXJyZW5jeRgHIAEoCVIMZmlhdEN1cnJlbmN5EjgKCXRpbWVz'
    'dGFtcBgIIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCXRpbWVzdGFtcBIWCgZzdG'
    'F0dXMYCSABKAlSBnN0YXR1cxIQCgNmZWUYCiABKAFSA2ZlZRIjCg1leGNoYW5nZV9yYXRlGAsg'
    'ASgBUgxleGNoYW5nZVJhdGUSHAoJcmVmZXJlbmNlGAwgASgJUglyZWZlcmVuY2USIgoNaXNfc2'
    'VuZF90b3B1cBgNIAEoCFILaXNTZW5kVG9wdXA=');

@$core.Deprecated('Use getCryptoTransactionsResponseDescriptor instead')
const GetCryptoTransactionsResponse$json = {
  '1': 'GetCryptoTransactionsResponse',
  '2': [
    {
      '1': 'transactions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoTransaction',
      '10': 'transactions'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
  ],
};

/// Descriptor for `GetCryptoTransactionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoTransactionsResponseDescriptor =
    $convert.base64Decode(
        'Ch1HZXRDcnlwdG9UcmFuc2FjdGlvbnNSZXNwb25zZRI5Cgx0cmFuc2FjdGlvbnMYASADKAsyFS'
        '5wYi5DcnlwdG9UcmFuc2FjdGlvblIMdHJhbnNhY3Rpb25zEh8KC3RvdGFsX2NvdW50GAIgASgF'
        'Ugp0b3RhbENvdW50');

@$core.Deprecated('Use buyCryptoRequestDescriptor instead')
const BuyCryptoRequest$json = {
  '1': 'BuyCryptoRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'fiat_amount', '3': 3, '4': 1, '5': 1, '10': 'fiatAmount'},
    {'1': 'fiat_currency', '3': 4, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'transaction_pin', '3': 5, '4': 1, '5': 9, '10': 'transactionPin'},
    {'1': 'idempotency_key', '3': 6, '4': 1, '5': 9, '10': 'idempotencyKey'},
    {'1': 'wallet_id', '3': 7, '4': 1, '5': 9, '10': 'walletId'},
  ],
};

/// Descriptor for `BuyCryptoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List buyCryptoRequestDescriptor = $convert.base64Decode(
    'ChBCdXlDcnlwdG9SZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIbCgljcnlwdG9faW'
    'QYAiABKAlSCGNyeXB0b0lkEh8KC2ZpYXRfYW1vdW50GAMgASgBUgpmaWF0QW1vdW50EiMKDWZp'
    'YXRfY3VycmVuY3kYBCABKAlSDGZpYXRDdXJyZW5jeRInCg90cmFuc2FjdGlvbl9waW4YBSABKA'
    'lSDnRyYW5zYWN0aW9uUGluEicKD2lkZW1wb3RlbmN5X2tleRgGIAEoCVIOaWRlbXBvdGVuY3lL'
    'ZXkSGwoJd2FsbGV0X2lkGAcgASgJUgh3YWxsZXRJZA==');

@$core.Deprecated('Use buyCryptoResponseDescriptor instead')
const BuyCryptoResponse$json = {
  '1': 'BuyCryptoResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'crypto_amount', '3': 3, '4': 1, '5': 1, '10': 'cryptoAmount'},
    {'1': 'fiat_amount', '3': 4, '4': 1, '5': 1, '10': 'fiatAmount'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {'1': 'fee', '3': 6, '4': 1, '5': 1, '10': 'fee'},
    {'1': 'exchange_rate', '3': 7, '4': 1, '5': 1, '10': 'exchangeRate'},
    {'1': 'net_amount', '3': 8, '4': 1, '5': 1, '10': 'netAmount'},
    {'1': 'wallet_id', '3': 9, '4': 1, '5': 9, '10': 'walletId'},
    {'1': 'provider_rate', '3': 10, '4': 1, '5': 1, '10': 'providerRate'},
    {'1': 'quoted_rate', '3': 11, '4': 1, '5': 1, '10': 'quotedRate'},
    {'1': 'spread_amount', '3': 12, '4': 1, '5': 1, '10': 'spreadAmount'},
  ],
};

/// Descriptor for `BuyCryptoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List buyCryptoResponseDescriptor = $convert.base64Decode(
    'ChFCdXlDcnlwdG9SZXNwb25zZRIlCg50cmFuc2FjdGlvbl9pZBgBIAEoCVINdHJhbnNhY3Rpb2'
    '5JZBIbCgljcnlwdG9faWQYAiABKAlSCGNyeXB0b0lkEiMKDWNyeXB0b19hbW91bnQYAyABKAFS'
    'DGNyeXB0b0Ftb3VudBIfCgtmaWF0X2Ftb3VudBgEIAEoAVIKZmlhdEFtb3VudBIWCgZzdGF0dX'
    'MYBSABKAlSBnN0YXR1cxIQCgNmZWUYBiABKAFSA2ZlZRIjCg1leGNoYW5nZV9yYXRlGAcgASgB'
    'UgxleGNoYW5nZVJhdGUSHQoKbmV0X2Ftb3VudBgIIAEoAVIJbmV0QW1vdW50EhsKCXdhbGxldF'
    '9pZBgJIAEoCVIId2FsbGV0SWQSIwoNcHJvdmlkZXJfcmF0ZRgKIAEoAVIMcHJvdmlkZXJSYXRl'
    'Eh8KC3F1b3RlZF9yYXRlGAsgASgBUgpxdW90ZWRSYXRlEiMKDXNwcmVhZF9hbW91bnQYDCABKA'
    'FSDHNwcmVhZEFtb3VudA==');

@$core.Deprecated('Use sellCryptoRequestDescriptor instead')
const SellCryptoRequest$json = {
  '1': 'SellCryptoRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'crypto_amount', '3': 3, '4': 1, '5': 1, '10': 'cryptoAmount'},
    {'1': 'fiat_currency', '3': 4, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'transaction_pin', '3': 5, '4': 1, '5': 9, '10': 'transactionPin'},
    {'1': 'idempotency_key', '3': 6, '4': 1, '5': 9, '10': 'idempotencyKey'},
    {'1': 'wallet_id', '3': 7, '4': 1, '5': 9, '10': 'walletId'},
  ],
};

/// Descriptor for `SellCryptoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sellCryptoRequestDescriptor = $convert.base64Decode(
    'ChFTZWxsQ3J5cHRvUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSGwoJY3J5cHRvX2'
    'lkGAIgASgJUghjcnlwdG9JZBIjCg1jcnlwdG9fYW1vdW50GAMgASgBUgxjcnlwdG9BbW91bnQS'
    'IwoNZmlhdF9jdXJyZW5jeRgEIAEoCVIMZmlhdEN1cnJlbmN5EicKD3RyYW5zYWN0aW9uX3Bpbh'
    'gFIAEoCVIOdHJhbnNhY3Rpb25QaW4SJwoPaWRlbXBvdGVuY3lfa2V5GAYgASgJUg5pZGVtcG90'
    'ZW5jeUtleRIbCgl3YWxsZXRfaWQYByABKAlSCHdhbGxldElk');

@$core.Deprecated('Use sellCryptoResponseDescriptor instead')
const SellCryptoResponse$json = {
  '1': 'SellCryptoResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'fiat_amount', '3': 3, '4': 1, '5': 1, '10': 'fiatAmount'},
    {'1': 'crypto_amount', '3': 4, '4': 1, '5': 1, '10': 'cryptoAmount'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {'1': 'fee', '3': 6, '4': 1, '5': 1, '10': 'fee'},
    {'1': 'exchange_rate', '3': 7, '4': 1, '5': 1, '10': 'exchangeRate'},
    {'1': 'net_amount', '3': 8, '4': 1, '5': 1, '10': 'netAmount'},
    {'1': 'wallet_id', '3': 9, '4': 1, '5': 9, '10': 'walletId'},
    {'1': 'provider_rate', '3': 10, '4': 1, '5': 1, '10': 'providerRate'},
    {'1': 'quoted_rate', '3': 11, '4': 1, '5': 1, '10': 'quotedRate'},
    {'1': 'spread_amount', '3': 12, '4': 1, '5': 1, '10': 'spreadAmount'},
  ],
};

/// Descriptor for `SellCryptoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sellCryptoResponseDescriptor = $convert.base64Decode(
    'ChJTZWxsQ3J5cHRvUmVzcG9uc2USJQoOdHJhbnNhY3Rpb25faWQYASABKAlSDXRyYW5zYWN0aW'
    '9uSWQSGwoJY3J5cHRvX2lkGAIgASgJUghjcnlwdG9JZBIfCgtmaWF0X2Ftb3VudBgDIAEoAVIK'
    'ZmlhdEFtb3VudBIjCg1jcnlwdG9fYW1vdW50GAQgASgBUgxjcnlwdG9BbW91bnQSFgoGc3RhdH'
    'VzGAUgASgJUgZzdGF0dXMSEAoDZmVlGAYgASgBUgNmZWUSIwoNZXhjaGFuZ2VfcmF0ZRgHIAEo'
    'AVIMZXhjaGFuZ2VSYXRlEh0KCm5ldF9hbW91bnQYCCABKAFSCW5ldEFtb3VudBIbCgl3YWxsZX'
    'RfaWQYCSABKAlSCHdhbGxldElkEiMKDXByb3ZpZGVyX3JhdGUYCiABKAFSDHByb3ZpZGVyUmF0'
    'ZRIfCgtxdW90ZWRfcmF0ZRgLIAEoAVIKcXVvdGVkUmF0ZRIjCg1zcHJlYWRfYW1vdW50GAwgAS'
    'gBUgxzcHJlYWRBbW91bnQ=');

@$core.Deprecated('Use convertCryptoRequestDescriptor instead')
const ConvertCryptoRequest$json = {
  '1': 'ConvertCryptoRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'from_crypto_id', '3': 2, '4': 1, '5': 9, '10': 'fromCryptoId'},
    {'1': 'to_crypto_id', '3': 3, '4': 1, '5': 9, '10': 'toCryptoId'},
    {'1': 'from_amount', '3': 4, '4': 1, '5': 1, '10': 'fromAmount'},
    {'1': 'transaction_pin', '3': 5, '4': 1, '5': 9, '10': 'transactionPin'},
    {'1': 'idempotency_key', '3': 6, '4': 1, '5': 9, '10': 'idempotencyKey'},
  ],
};

/// Descriptor for `ConvertCryptoRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List convertCryptoRequestDescriptor = $convert.base64Decode(
    'ChRDb252ZXJ0Q3J5cHRvUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSJAoOZnJvbV'
    '9jcnlwdG9faWQYAiABKAlSDGZyb21DcnlwdG9JZBIgCgx0b19jcnlwdG9faWQYAyABKAlSCnRv'
    'Q3J5cHRvSWQSHwoLZnJvbV9hbW91bnQYBCABKAFSCmZyb21BbW91bnQSJwoPdHJhbnNhY3Rpb2'
    '5fcGluGAUgASgJUg50cmFuc2FjdGlvblBpbhInCg9pZGVtcG90ZW5jeV9rZXkYBiABKAlSDmlk'
    'ZW1wb3RlbmN5S2V5');

@$core.Deprecated('Use convertCryptoResponseDescriptor instead')
const ConvertCryptoResponse$json = {
  '1': 'ConvertCryptoResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'to_amount', '3': 2, '4': 1, '5': 1, '10': 'toAmount'},
    {'1': 'rate', '3': 3, '4': 1, '5': 1, '10': 'rate'},
    {'1': 'status', '3': 4, '4': 1, '5': 9, '10': 'status'},
    {'1': 'fee', '3': 5, '4': 1, '5': 1, '10': 'fee'},
    {'1': 'from_amount', '3': 6, '4': 1, '5': 1, '10': 'fromAmount'},
  ],
};

/// Descriptor for `ConvertCryptoResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List convertCryptoResponseDescriptor = $convert.base64Decode(
    'ChVDb252ZXJ0Q3J5cHRvUmVzcG9uc2USJQoOdHJhbnNhY3Rpb25faWQYASABKAlSDXRyYW5zYW'
    'N0aW9uSWQSGwoJdG9fYW1vdW50GAIgASgBUgh0b0Ftb3VudBISCgRyYXRlGAMgASgBUgRyYXRl'
    'EhYKBnN0YXR1cxgEIAEoCVIGc3RhdHVzEhAKA2ZlZRgFIAEoAVIDZmVlEh8KC2Zyb21fYW1vdW'
    '50GAYgASgBUgpmcm9tQW1vdW50');

@$core.Deprecated('Use getWalletsRequestDescriptor instead')
const GetWalletsRequest$json = {
  '1': 'GetWalletsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GetWalletsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWalletsRequestDescriptor = $convert.base64Decode(
    'ChFHZXRXYWxsZXRzUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use cryptoWalletDescriptor instead')
const CryptoWallet$json = {
  '1': 'CryptoWallet',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'crypto_symbol', '3': 3, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'address', '3': 4, '4': 1, '5': 9, '10': 'address'},
    {'1': 'balance', '3': 5, '4': 1, '5': 1, '10': 'balance'},
    {'1': 'wallet_type', '3': 6, '4': 1, '5': 9, '10': 'walletType'},
    {'1': 'chain', '3': 7, '4': 1, '5': 9, '10': 'chain'},
    {'1': 'crypto_name', '3': 8, '4': 1, '5': 9, '10': 'cryptoName'},
  ],
};

/// Descriptor for `CryptoWallet`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cryptoWalletDescriptor = $convert.base64Decode(
    'CgxDcnlwdG9XYWxsZXQSDgoCaWQYASABKAlSAmlkEhsKCWNyeXB0b19pZBgCIAEoCVIIY3J5cH'
    'RvSWQSIwoNY3J5cHRvX3N5bWJvbBgDIAEoCVIMY3J5cHRvU3ltYm9sEhgKB2FkZHJlc3MYBCAB'
    'KAlSB2FkZHJlc3MSGAoHYmFsYW5jZRgFIAEoAVIHYmFsYW5jZRIfCgt3YWxsZXRfdHlwZRgGIA'
    'EoCVIKd2FsbGV0VHlwZRIUCgVjaGFpbhgHIAEoCVIFY2hhaW4SHwoLY3J5cHRvX25hbWUYCCAB'
    'KAlSCmNyeXB0b05hbWU=');

@$core.Deprecated('Use getWalletsResponseDescriptor instead')
const GetWalletsResponse$json = {
  '1': 'GetWalletsResponse',
  '2': [
    {
      '1': 'wallets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoWallet',
      '10': 'wallets'
    },
  ],
};

/// Descriptor for `GetWalletsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWalletsResponseDescriptor = $convert.base64Decode(
    'ChJHZXRXYWxsZXRzUmVzcG9uc2USKgoHd2FsbGV0cxgBIAMoCzIQLnBiLkNyeXB0b1dhbGxldF'
    'IHd2FsbGV0cw==');

@$core.Deprecated('Use createWalletRequestDescriptor instead')
const CreateWalletRequest$json = {
  '1': 'CreateWalletRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'wallet_type', '3': 3, '4': 1, '5': 9, '10': 'walletType'},
    {'1': 'chain', '3': 4, '4': 1, '5': 9, '10': 'chain'},
  ],
};

/// Descriptor for `CreateWalletRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWalletRequestDescriptor = $convert.base64Decode(
    'ChNDcmVhdGVXYWxsZXRSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIbCgljcnlwdG'
    '9faWQYAiABKAlSCGNyeXB0b0lkEh8KC3dhbGxldF90eXBlGAMgASgJUgp3YWxsZXRUeXBlEhQK'
    'BWNoYWluGAQgASgJUgVjaGFpbg==');

@$core.Deprecated('Use createWalletResponseDescriptor instead')
const CreateWalletResponse$json = {
  '1': 'CreateWalletResponse',
  '2': [
    {'1': 'wallet_id', '3': 1, '4': 1, '5': 9, '10': 'walletId'},
    {'1': 'address', '3': 2, '4': 1, '5': 9, '10': 'address'},
    {'1': 'crypto_id', '3': 3, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'status', '3': 4, '4': 1, '5': 9, '10': 'status'},
    {'1': 'chain', '3': 5, '4': 1, '5': 9, '10': 'chain'},
    {'1': 'crypto_name', '3': 6, '4': 1, '5': 9, '10': 'cryptoName'},
  ],
};

/// Descriptor for `CreateWalletResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWalletResponseDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVXYWxsZXRSZXNwb25zZRIbCgl3YWxsZXRfaWQYASABKAlSCHdhbGxldElkEhgKB2'
    'FkZHJlc3MYAiABKAlSB2FkZHJlc3MSGwoJY3J5cHRvX2lkGAMgASgJUghjcnlwdG9JZBIWCgZz'
    'dGF0dXMYBCABKAlSBnN0YXR1cxIUCgVjaGFpbhgFIAEoCVIFY2hhaW4SHwoLY3J5cHRvX25hbW'
    'UYBiABKAlSCmNyeXB0b05hbWU=');

@$core.Deprecated('Use batchCreateWalletsRequestDescriptor instead')
const BatchCreateWalletsRequest$json = {
  '1': 'BatchCreateWalletsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `BatchCreateWalletsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List batchCreateWalletsRequestDescriptor =
    $convert.base64Decode(
        'ChlCYXRjaENyZWF0ZVdhbGxldHNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZA==');

@$core.Deprecated('Use batchCreateWalletsResponseDescriptor instead')
const BatchCreateWalletsResponse$json = {
  '1': 'BatchCreateWalletsResponse',
  '2': [
    {
      '1': 'wallets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoWallet',
      '10': 'wallets'
    },
    {'1': 'created_count', '3': 2, '4': 1, '5': 5, '10': 'createdCount'},
    {'1': 'failed_count', '3': 3, '4': 1, '5': 5, '10': 'failedCount'},
  ],
};

/// Descriptor for `BatchCreateWalletsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List batchCreateWalletsResponseDescriptor =
    $convert.base64Decode(
        'ChpCYXRjaENyZWF0ZVdhbGxldHNSZXNwb25zZRIqCgd3YWxsZXRzGAEgAygLMhAucGIuQ3J5cH'
        'RvV2FsbGV0Ugd3YWxsZXRzEiMKDWNyZWF0ZWRfY291bnQYAiABKAVSDGNyZWF0ZWRDb3VudBIh'
        'CgxmYWlsZWRfY291bnQYAyABKAVSC2ZhaWxlZENvdW50');

@$core.Deprecated('Use getWalletBalanceRequestDescriptor instead')
const GetWalletBalanceRequest$json = {
  '1': 'GetWalletBalanceRequest',
  '2': [
    {'1': 'wallet_id', '3': 1, '4': 1, '5': 9, '10': 'walletId'},
  ],
};

/// Descriptor for `GetWalletBalanceRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWalletBalanceRequestDescriptor =
    $convert.base64Decode(
        'ChdHZXRXYWxsZXRCYWxhbmNlUmVxdWVzdBIbCgl3YWxsZXRfaWQYASABKAlSCHdhbGxldElk');

@$core.Deprecated('Use getWalletBalanceResponseDescriptor instead')
const GetWalletBalanceResponse$json = {
  '1': 'GetWalletBalanceResponse',
  '2': [
    {'1': 'wallet_id', '3': 1, '4': 1, '5': 9, '10': 'walletId'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'balance', '3': 3, '4': 1, '5': 1, '10': 'balance'},
    {'1': 'fiat_value', '3': 4, '4': 1, '5': 1, '10': 'fiatValue'},
  ],
};

/// Descriptor for `GetWalletBalanceResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWalletBalanceResponseDescriptor = $convert.base64Decode(
    'ChhHZXRXYWxsZXRCYWxhbmNlUmVzcG9uc2USGwoJd2FsbGV0X2lkGAEgASgJUgh3YWxsZXRJZB'
    'IbCgljcnlwdG9faWQYAiABKAlSCGNyeXB0b0lkEhgKB2JhbGFuY2UYAyABKAFSB2JhbGFuY2US'
    'HQoKZmlhdF92YWx1ZRgEIAEoAVIJZmlhdFZhbHVl');

@$core.Deprecated('Use cryptoWatchlistProtoDescriptor instead')
const CryptoWatchlistProto$json = {
  '1': 'CryptoWatchlistProto',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'crypto_ids', '3': 4, '4': 3, '5': 9, '10': 'cryptoIds'},
    {
      '1': 'created_at',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'updated_at',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'updatedAt'
    },
  ],
};

/// Descriptor for `CryptoWatchlistProto`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cryptoWatchlistProtoDescriptor = $convert.base64Decode(
    'ChRDcnlwdG9XYXRjaGxpc3RQcm90bxIOCgJpZBgBIAEoCVICaWQSEgoEbmFtZRgCIAEoCVIEbm'
    'FtZRIgCgtkZXNjcmlwdGlvbhgDIAEoCVILZGVzY3JpcHRpb24SHQoKY3J5cHRvX2lkcxgEIAMo'
    'CVIJY3J5cHRvSWRzEjkKCmNyZWF0ZWRfYXQYBSABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZX'
    'N0YW1wUgljcmVhdGVkQXQSOQoKdXBkYXRlZF9hdBgGIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5U'
    'aW1lc3RhbXBSCXVwZGF0ZWRBdA==');

@$core.Deprecated('Use createWatchlistRequestDescriptor instead')
const CreateWatchlistRequest$json = {
  '1': 'CreateWatchlistRequest',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 2, '4': 1, '5': 9, '10': 'description'},
  ],
};

/// Descriptor for `CreateWatchlistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWatchlistRequestDescriptor =
    $convert.base64Decode(
        'ChZDcmVhdGVXYXRjaGxpc3RSZXF1ZXN0EhIKBG5hbWUYASABKAlSBG5hbWUSIAoLZGVzY3JpcH'
        'Rpb24YAiABKAlSC2Rlc2NyaXB0aW9u');

@$core.Deprecated('Use createWatchlistResponseDescriptor instead')
const CreateWatchlistResponse$json = {
  '1': 'CreateWatchlistResponse',
  '2': [
    {
      '1': 'watchlist',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.CryptoWatchlistProto',
      '10': 'watchlist'
    },
  ],
};

/// Descriptor for `CreateWatchlistResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createWatchlistResponseDescriptor =
    $convert.base64Decode(
        'ChdDcmVhdGVXYXRjaGxpc3RSZXNwb25zZRI2Cgl3YXRjaGxpc3QYASABKAsyGC5wYi5DcnlwdG'
        '9XYXRjaGxpc3RQcm90b1IJd2F0Y2hsaXN0');

@$core.Deprecated('Use getWatchlistsRequestDescriptor instead')
const GetWatchlistsRequest$json = {
  '1': 'GetWatchlistsRequest',
};

/// Descriptor for `GetWatchlistsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWatchlistsRequestDescriptor =
    $convert.base64Decode('ChRHZXRXYXRjaGxpc3RzUmVxdWVzdA==');

@$core.Deprecated('Use getWatchlistsResponseDescriptor instead')
const GetWatchlistsResponse$json = {
  '1': 'GetWatchlistsResponse',
  '2': [
    {
      '1': 'watchlists',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoWatchlistProto',
      '10': 'watchlists'
    },
  ],
};

/// Descriptor for `GetWatchlistsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWatchlistsResponseDescriptor = $convert.base64Decode(
    'ChVHZXRXYXRjaGxpc3RzUmVzcG9uc2USOAoKd2F0Y2hsaXN0cxgBIAMoCzIYLnBiLkNyeXB0b1'
    'dhdGNobGlzdFByb3RvUgp3YXRjaGxpc3Rz');

@$core.Deprecated('Use addToWatchlistRequestDescriptor instead')
const AddToWatchlistRequest$json = {
  '1': 'AddToWatchlistRequest',
  '2': [
    {'1': 'watchlist_id', '3': 1, '4': 1, '5': 9, '10': 'watchlistId'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
  ],
};

/// Descriptor for `AddToWatchlistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addToWatchlistRequestDescriptor = $convert.base64Decode(
    'ChVBZGRUb1dhdGNobGlzdFJlcXVlc3QSIQoMd2F0Y2hsaXN0X2lkGAEgASgJUgt3YXRjaGxpc3'
    'RJZBIbCgljcnlwdG9faWQYAiABKAlSCGNyeXB0b0lk');

@$core.Deprecated('Use addToWatchlistResponseDescriptor instead')
const AddToWatchlistResponse$json = {
  '1': 'AddToWatchlistResponse',
  '2': [
    {
      '1': 'watchlist',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.CryptoWatchlistProto',
      '10': 'watchlist'
    },
  ],
};

/// Descriptor for `AddToWatchlistResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List addToWatchlistResponseDescriptor =
    $convert.base64Decode(
        'ChZBZGRUb1dhdGNobGlzdFJlc3BvbnNlEjYKCXdhdGNobGlzdBgBIAEoCzIYLnBiLkNyeXB0b1'
        'dhdGNobGlzdFByb3RvUgl3YXRjaGxpc3Q=');

@$core.Deprecated('Use removeFromWatchlistRequestDescriptor instead')
const RemoveFromWatchlistRequest$json = {
  '1': 'RemoveFromWatchlistRequest',
  '2': [
    {'1': 'watchlist_id', '3': 1, '4': 1, '5': 9, '10': 'watchlistId'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
  ],
};

/// Descriptor for `RemoveFromWatchlistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeFromWatchlistRequestDescriptor =
    $convert.base64Decode(
        'ChpSZW1vdmVGcm9tV2F0Y2hsaXN0UmVxdWVzdBIhCgx3YXRjaGxpc3RfaWQYASABKAlSC3dhdG'
        'NobGlzdElkEhsKCWNyeXB0b19pZBgCIAEoCVIIY3J5cHRvSWQ=');

@$core.Deprecated('Use removeFromWatchlistResponseDescriptor instead')
const RemoveFromWatchlistResponse$json = {
  '1': 'RemoveFromWatchlistResponse',
  '2': [
    {
      '1': 'watchlist',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.CryptoWatchlistProto',
      '10': 'watchlist'
    },
  ],
};

/// Descriptor for `RemoveFromWatchlistResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List removeFromWatchlistResponseDescriptor =
    $convert.base64Decode(
        'ChtSZW1vdmVGcm9tV2F0Y2hsaXN0UmVzcG9uc2USNgoJd2F0Y2hsaXN0GAEgASgLMhgucGIuQ3'
        'J5cHRvV2F0Y2hsaXN0UHJvdG9SCXdhdGNobGlzdA==');

@$core.Deprecated('Use deleteWatchlistRequestDescriptor instead')
const DeleteWatchlistRequest$json = {
  '1': 'DeleteWatchlistRequest',
  '2': [
    {'1': 'watchlist_id', '3': 1, '4': 1, '5': 9, '10': 'watchlistId'},
  ],
};

/// Descriptor for `DeleteWatchlistRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteWatchlistRequestDescriptor =
    $convert.base64Decode(
        'ChZEZWxldGVXYXRjaGxpc3RSZXF1ZXN0EiEKDHdhdGNobGlzdF9pZBgBIAEoCVILd2F0Y2hsaX'
        'N0SWQ=');

@$core.Deprecated('Use deleteWatchlistResponseDescriptor instead')
const DeleteWatchlistResponse$json = {
  '1': 'DeleteWatchlistResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `DeleteWatchlistResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteWatchlistResponseDescriptor =
    $convert.base64Decode(
        'ChdEZWxldGVXYXRjaGxpc3RSZXNwb25zZRIYCgdzdWNjZXNzGAEgASgIUgdzdWNjZXNz');

@$core.Deprecated('Use toggleFavoriteRequestDescriptor instead')
const ToggleFavoriteRequest$json = {
  '1': 'ToggleFavoriteRequest',
  '2': [
    {'1': 'crypto_id', '3': 1, '4': 1, '5': 9, '10': 'cryptoId'},
  ],
};

/// Descriptor for `ToggleFavoriteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavoriteRequestDescriptor = $convert.base64Decode(
    'ChVUb2dnbGVGYXZvcml0ZVJlcXVlc3QSGwoJY3J5cHRvX2lkGAEgASgJUghjcnlwdG9JZA==');

@$core.Deprecated('Use toggleFavoriteResponseDescriptor instead')
const ToggleFavoriteResponse$json = {
  '1': 'ToggleFavoriteResponse',
  '2': [
    {'1': 'is_favorite', '3': 1, '4': 1, '5': 8, '10': 'isFavorite'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `ToggleFavoriteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List toggleFavoriteResponseDescriptor =
    $convert.base64Decode(
        'ChZUb2dnbGVGYXZvcml0ZVJlc3BvbnNlEh8KC2lzX2Zhdm9yaXRlGAEgASgIUgppc0Zhdm9yaX'
        'RlEhgKB21lc3NhZ2UYAiABKAlSB21lc3NhZ2U=');

@$core.Deprecated('Use getPlatformCryptoPortfolioRequestDescriptor instead')
const GetPlatformCryptoPortfolioRequest$json = {
  '1': 'GetPlatformCryptoPortfolioRequest',
  '2': [
    {'1': 'fiat_currency', '3': 1, '4': 1, '5': 9, '10': 'fiatCurrency'},
  ],
};

/// Descriptor for `GetPlatformCryptoPortfolioRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlatformCryptoPortfolioRequestDescriptor =
    $convert.base64Decode(
        'CiFHZXRQbGF0Zm9ybUNyeXB0b1BvcnRmb2xpb1JlcXVlc3QSIwoNZmlhdF9jdXJyZW5jeRgBIA'
        'EoCVIMZmlhdEN1cnJlbmN5');

@$core.Deprecated('Use assetAllocationDescriptor instead')
const AssetAllocation$json = {
  '1': 'AssetAllocation',
  '2': [
    {'1': 'crypto_id', '3': 1, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'symbol', '3': 2, '4': 1, '5': 9, '10': 'symbol'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'total_balance', '3': 4, '4': 1, '5': 1, '10': 'totalBalance'},
    {'1': 'total_fiat_value', '3': 5, '4': 1, '5': 1, '10': 'totalFiatValue'},
    {'1': 'current_price', '3': 6, '4': 1, '5': 1, '10': 'currentPrice'},
    {
      '1': 'allocation_percentage',
      '3': 7,
      '4': 1,
      '5': 1,
      '10': 'allocationPercentage'
    },
    {'1': 'holders_count', '3': 8, '4': 1, '5': 5, '10': 'holdersCount'},
    {'1': 'price_change_24h', '3': 9, '4': 1, '5': 1, '10': 'priceChange24h'},
  ],
};

/// Descriptor for `AssetAllocation`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List assetAllocationDescriptor = $convert.base64Decode(
    'Cg9Bc3NldEFsbG9jYXRpb24SGwoJY3J5cHRvX2lkGAEgASgJUghjcnlwdG9JZBIWCgZzeW1ib2'
    'wYAiABKAlSBnN5bWJvbBISCgRuYW1lGAMgASgJUgRuYW1lEiMKDXRvdGFsX2JhbGFuY2UYBCAB'
    'KAFSDHRvdGFsQmFsYW5jZRIoChB0b3RhbF9maWF0X3ZhbHVlGAUgASgBUg50b3RhbEZpYXRWYW'
    'x1ZRIjCg1jdXJyZW50X3ByaWNlGAYgASgBUgxjdXJyZW50UHJpY2USMwoVYWxsb2NhdGlvbl9w'
    'ZXJjZW50YWdlGAcgASgBUhRhbGxvY2F0aW9uUGVyY2VudGFnZRIjCg1ob2xkZXJzX2NvdW50GA'
    'ggASgFUgxob2xkZXJzQ291bnQSKAoQcHJpY2VfY2hhbmdlXzI0aBgJIAEoAVIOcHJpY2VDaGFu'
    'Z2UyNGg=');

@$core.Deprecated('Use platformCryptoStatsDescriptor instead')
const PlatformCryptoStats$json = {
  '1': 'PlatformCryptoStats',
  '2': [
    {
      '1': 'total_users_with_holdings',
      '3': 1,
      '4': 1,
      '5': 5,
      '10': 'totalUsersWithHoldings'
    },
    {'1': 'total_wallets', '3': 2, '4': 1, '5': 5, '10': 'totalWallets'},
    {
      '1': 'total_transactions',
      '3': 3,
      '4': 1,
      '5': 5,
      '10': 'totalTransactions'
    },
    {
      '1': 'total_unique_assets',
      '3': 4,
      '4': 1,
      '5': 5,
      '10': 'totalUniqueAssets'
    },
  ],
};

/// Descriptor for `PlatformCryptoStats`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List platformCryptoStatsDescriptor = $convert.base64Decode(
    'ChNQbGF0Zm9ybUNyeXB0b1N0YXRzEjkKGXRvdGFsX3VzZXJzX3dpdGhfaG9sZGluZ3MYASABKA'
    'VSFnRvdGFsVXNlcnNXaXRoSG9sZGluZ3MSIwoNdG90YWxfd2FsbGV0cxgCIAEoBVIMdG90YWxX'
    'YWxsZXRzEi0KEnRvdGFsX3RyYW5zYWN0aW9ucxgDIAEoBVIRdG90YWxUcmFuc2FjdGlvbnMSLg'
    'oTdG90YWxfdW5pcXVlX2Fzc2V0cxgEIAEoBVIRdG90YWxVbmlxdWVBc3NldHM=');

@$core.Deprecated('Use getPlatformCryptoPortfolioResponseDescriptor instead')
const GetPlatformCryptoPortfolioResponse$json = {
  '1': 'GetPlatformCryptoPortfolioResponse',
  '2': [
    {
      '1': 'total_portfolio_value',
      '3': 1,
      '4': 1,
      '5': 1,
      '10': 'totalPortfolioValue'
    },
    {'1': 'fiat_currency', '3': 2, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {
      '1': 'assets',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pb.AssetAllocation',
      '10': 'assets'
    },
    {
      '1': 'stats',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.pb.PlatformCryptoStats',
      '10': 'stats'
    },
    {
      '1': 'last_updated',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'lastUpdated'
    },
  ],
};

/// Descriptor for `GetPlatformCryptoPortfolioResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlatformCryptoPortfolioResponseDescriptor = $convert.base64Decode(
    'CiJHZXRQbGF0Zm9ybUNyeXB0b1BvcnRmb2xpb1Jlc3BvbnNlEjIKFXRvdGFsX3BvcnRmb2xpb1'
    '92YWx1ZRgBIAEoAVITdG90YWxQb3J0Zm9saW9WYWx1ZRIjCg1maWF0X2N1cnJlbmN5GAIgASgJ'
    'UgxmaWF0Q3VycmVuY3kSKwoGYXNzZXRzGAMgAygLMhMucGIuQXNzZXRBbGxvY2F0aW9uUgZhc3'
    'NldHMSLQoFc3RhdHMYBCABKAsyFy5wYi5QbGF0Zm9ybUNyeXB0b1N0YXRzUgVzdGF0cxI9Cgxs'
    'YXN0X3VwZGF0ZWQYBSABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgtsYXN0VXBkYX'
    'RlZA==');

@$core.Deprecated('Use getPlatformCryptoTransactionsRequestDescriptor instead')
const GetPlatformCryptoTransactionsRequest$json = {
  '1': 'GetPlatformCryptoTransactionsRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 2, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'status_filter', '3': 3, '4': 1, '5': 9, '10': 'statusFilter'},
    {'1': 'type_filter', '3': 4, '4': 1, '5': 9, '10': 'typeFilter'},
  ],
};

/// Descriptor for `GetPlatformCryptoTransactionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlatformCryptoTransactionsRequestDescriptor =
    $convert.base64Decode(
        'CiRHZXRQbGF0Zm9ybUNyeXB0b1RyYW5zYWN0aW9uc1JlcXVlc3QSEgoEcGFnZRgBIAEoBVIEcG'
        'FnZRIZCghwZXJfcGFnZRgCIAEoBVIHcGVyUGFnZRIjCg1zdGF0dXNfZmlsdGVyGAMgASgJUgxz'
        'dGF0dXNGaWx0ZXISHwoLdHlwZV9maWx0ZXIYBCABKAlSCnR5cGVGaWx0ZXI=');

@$core.Deprecated('Use getPlatformCryptoTransactionsResponseDescriptor instead')
const GetPlatformCryptoTransactionsResponse$json = {
  '1': 'GetPlatformCryptoTransactionsResponse',
  '2': [
    {
      '1': 'transactions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoTransaction',
      '10': 'transactions'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `GetPlatformCryptoTransactionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPlatformCryptoTransactionsResponseDescriptor =
    $convert.base64Decode(
        'CiVHZXRQbGF0Zm9ybUNyeXB0b1RyYW5zYWN0aW9uc1Jlc3BvbnNlEjkKDHRyYW5zYWN0aW9ucx'
        'gBIAMoCzIVLnBiLkNyeXB0b1RyYW5zYWN0aW9uUgx0cmFuc2FjdGlvbnMSHwoLdG90YWxfY291'
        'bnQYAiABKAVSCnRvdGFsQ291bnQSEgoEcGFnZRgDIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgEIA'
        'EoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use cryptoNewsItemDescriptor instead')
const CryptoNewsItem$json = {
  '1': 'CryptoNewsItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'title', '3': 2, '4': 1, '5': 9, '10': 'title'},
    {'1': 'url', '3': 3, '4': 1, '5': 9, '10': 'url'},
    {
      '1': 'published_at',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'publishedAt'
    },
    {'1': 'currencies', '3': 5, '4': 3, '5': 9, '10': 'currencies'},
    {'1': 'source', '3': 6, '4': 1, '5': 9, '10': 'source'},
    {'1': 'sentiment', '3': 7, '4': 1, '5': 9, '10': 'sentiment'},
    {'1': 'votes_positive', '3': 8, '4': 1, '5': 5, '10': 'votesPositive'},
    {'1': 'votes_negative', '3': 9, '4': 1, '5': 5, '10': 'votesNegative'},
  ],
};

/// Descriptor for `CryptoNewsItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cryptoNewsItemDescriptor = $convert.base64Decode(
    'Cg5DcnlwdG9OZXdzSXRlbRIOCgJpZBgBIAEoCVICaWQSFAoFdGl0bGUYAiABKAlSBXRpdGxlEh'
    'AKA3VybBgDIAEoCVIDdXJsEj0KDHB1Ymxpc2hlZF9hdBgEIAEoCzIaLmdvb2dsZS5wcm90b2J1'
    'Zi5UaW1lc3RhbXBSC3B1Ymxpc2hlZEF0Eh4KCmN1cnJlbmNpZXMYBSADKAlSCmN1cnJlbmNpZX'
    'MSFgoGc291cmNlGAYgASgJUgZzb3VyY2USHAoJc2VudGltZW50GAcgASgJUglzZW50aW1lbnQS'
    'JQoOdm90ZXNfcG9zaXRpdmUYCCABKAVSDXZvdGVzUG9zaXRpdmUSJQoOdm90ZXNfbmVnYXRpdm'
    'UYCSABKAVSDXZvdGVzTmVnYXRpdmU=');

@$core.Deprecated('Use getCryptoNewsRequestDescriptor instead')
const GetCryptoNewsRequest$json = {
  '1': 'GetCryptoNewsRequest',
  '2': [
    {'1': 'currencies', '3': 1, '4': 3, '5': 9, '10': 'currencies'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `GetCryptoNewsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoNewsRequestDescriptor = $convert.base64Decode(
    'ChRHZXRDcnlwdG9OZXdzUmVxdWVzdBIeCgpjdXJyZW5jaWVzGAEgAygJUgpjdXJyZW5jaWVzEh'
    'QKBWxpbWl0GAIgASgFUgVsaW1pdA==');

@$core.Deprecated('Use getCryptoNewsResponseDescriptor instead')
const GetCryptoNewsResponse$json = {
  '1': 'GetCryptoNewsResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoNewsItem',
      '10': 'items'
    },
  ],
};

/// Descriptor for `GetCryptoNewsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoNewsResponseDescriptor = $convert.base64Decode(
    'ChVHZXRDcnlwdG9OZXdzUmVzcG9uc2USKAoFaXRlbXMYASADKAsyEi5wYi5DcnlwdG9OZXdzSX'
    'RlbVIFaXRlbXM=');

@$core.Deprecated('Use oHLCVPointDescriptor instead')
const OHLCVPoint$json = {
  '1': 'OHLCVPoint',
  '2': [
    {
      '1': 'timestamp',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'timestamp'
    },
    {'1': 'open', '3': 2, '4': 1, '5': 1, '10': 'open'},
    {'1': 'high', '3': 3, '4': 1, '5': 1, '10': 'high'},
    {'1': 'low', '3': 4, '4': 1, '5': 1, '10': 'low'},
    {'1': 'close', '3': 5, '4': 1, '5': 1, '10': 'close'},
    {'1': 'volume', '3': 6, '4': 1, '5': 1, '10': 'volume'},
  ],
};

/// Descriptor for `OHLCVPoint`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List oHLCVPointDescriptor = $convert.base64Decode(
    'CgpPSExDVlBvaW50EjgKCXRpbWVzdGFtcBgBIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3'
    'RhbXBSCXRpbWVzdGFtcBISCgRvcGVuGAIgASgBUgRvcGVuEhIKBGhpZ2gYAyABKAFSBGhpZ2gS'
    'EAoDbG93GAQgASgBUgNsb3cSFAoFY2xvc2UYBSABKAFSBWNsb3NlEhYKBnZvbHVtZRgGIAEoAV'
    'IGdm9sdW1l');

@$core.Deprecated('Use getOHLCVRequestDescriptor instead')
const GetOHLCVRequest$json = {
  '1': 'GetOHLCVRequest',
  '2': [
    {'1': 'crypto_id', '3': 1, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'vs_currency', '3': 2, '4': 1, '5': 9, '10': 'vsCurrency'},
    {'1': 'days', '3': 3, '4': 1, '5': 5, '10': 'days'},
  ],
};

/// Descriptor for `GetOHLCVRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOHLCVRequestDescriptor = $convert.base64Decode(
    'Cg9HZXRPSExDVlJlcXVlc3QSGwoJY3J5cHRvX2lkGAEgASgJUghjcnlwdG9JZBIfCgt2c19jdX'
    'JyZW5jeRgCIAEoCVIKdnNDdXJyZW5jeRISCgRkYXlzGAMgASgFUgRkYXlz');

@$core.Deprecated('Use getOHLCVResponseDescriptor instead')
const GetOHLCVResponse$json = {
  '1': 'GetOHLCVResponse',
  '2': [
    {
      '1': 'points',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.OHLCVPoint',
      '10': 'points'
    },
  ],
};

/// Descriptor for `GetOHLCVResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOHLCVResponseDescriptor = $convert.base64Decode(
    'ChBHZXRPSExDVlJlc3BvbnNlEiYKBnBvaW50cxgBIAMoCzIOLnBiLk9ITENWUG9pbnRSBnBvaW'
    '50cw==');

@$core.Deprecated('Use orderBookEntryDescriptor instead')
const OrderBookEntry$json = {
  '1': 'OrderBookEntry',
  '2': [
    {'1': 'price', '3': 1, '4': 1, '5': 9, '10': 'price'},
    {'1': 'volume', '3': 2, '4': 1, '5': 9, '10': 'volume'},
  ],
};

/// Descriptor for `OrderBookEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List orderBookEntryDescriptor = $convert.base64Decode(
    'Cg5PcmRlckJvb2tFbnRyeRIUCgVwcmljZRgBIAEoCVIFcHJpY2USFgoGdm9sdW1lGAIgASgJUg'
    'Z2b2x1bWU=');

@$core.Deprecated('Use getOrderBookRequestDescriptor instead')
const GetOrderBookRequest$json = {
  '1': 'GetOrderBookRequest',
  '2': [
    {'1': 'market', '3': 1, '4': 1, '5': 9, '10': 'market'},
  ],
};

/// Descriptor for `GetOrderBookRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOrderBookRequestDescriptor =
    $convert.base64Decode(
        'ChNHZXRPcmRlckJvb2tSZXF1ZXN0EhYKBm1hcmtldBgBIAEoCVIGbWFya2V0');

@$core.Deprecated('Use getOrderBookResponseDescriptor instead')
const GetOrderBookResponse$json = {
  '1': 'GetOrderBookResponse',
  '2': [
    {
      '1': 'bids',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.OrderBookEntry',
      '10': 'bids'
    },
    {
      '1': 'asks',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pb.OrderBookEntry',
      '10': 'asks'
    },
    {'1': 'market', '3': 3, '4': 1, '5': 9, '10': 'market'},
  ],
};

/// Descriptor for `GetOrderBookResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getOrderBookResponseDescriptor = $convert.base64Decode(
    'ChRHZXRPcmRlckJvb2tSZXNwb25zZRImCgRiaWRzGAEgAygLMhIucGIuT3JkZXJCb29rRW50cn'
    'lSBGJpZHMSJgoEYXNrcxgCIAMoCzISLnBiLk9yZGVyQm9va0VudHJ5UgRhc2tzEhYKBm1hcmtl'
    'dBgDIAEoCVIGbWFya2V0');

@$core.Deprecated('Use tradeEntryDescriptor instead')
const TradeEntry$json = {
  '1': 'TradeEntry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'price', '3': 2, '4': 1, '5': 9, '10': 'price'},
    {'1': 'volume', '3': 3, '4': 1, '5': 9, '10': 'volume'},
    {'1': 'side', '3': 4, '4': 1, '5': 9, '10': 'side'},
    {'1': 'market', '3': 5, '4': 1, '5': 9, '10': 'market'},
    {
      '1': 'created_at',
      '3': 6,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
  ],
};

/// Descriptor for `TradeEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List tradeEntryDescriptor = $convert.base64Decode(
    'CgpUcmFkZUVudHJ5Eg4KAmlkGAEgASgJUgJpZBIUCgVwcmljZRgCIAEoCVIFcHJpY2USFgoGdm'
    '9sdW1lGAMgASgJUgZ2b2x1bWUSEgoEc2lkZRgEIAEoCVIEc2lkZRIWCgZtYXJrZXQYBSABKAlS'
    'Bm1hcmtldBI5CgpjcmVhdGVkX2F0GAYgASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcF'
    'IJY3JlYXRlZEF0');

@$core.Deprecated('Use getRecentTradesRequestDescriptor instead')
const GetRecentTradesRequest$json = {
  '1': 'GetRecentTradesRequest',
  '2': [
    {'1': 'market', '3': 1, '4': 1, '5': 9, '10': 'market'},
  ],
};

/// Descriptor for `GetRecentTradesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getRecentTradesRequestDescriptor =
    $convert.base64Decode(
        'ChZHZXRSZWNlbnRUcmFkZXNSZXF1ZXN0EhYKBm1hcmtldBgBIAEoCVIGbWFya2V0');

@$core.Deprecated('Use getRecentTradesResponseDescriptor instead')
const GetRecentTradesResponse$json = {
  '1': 'GetRecentTradesResponse',
  '2': [
    {
      '1': 'trades',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.TradeEntry',
      '10': 'trades'
    },
  ],
};

/// Descriptor for `GetRecentTradesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getRecentTradesResponseDescriptor =
    $convert.base64Decode(
        'ChdHZXRSZWNlbnRUcmFkZXNSZXNwb25zZRImCgZ0cmFkZXMYASADKAsyDi5wYi5UcmFkZUVudH'
        'J5UgZ0cmFkZXM=');

@$core.Deprecated('Use getFearGreedIndexRequestDescriptor instead')
const GetFearGreedIndexRequest$json = {
  '1': 'GetFearGreedIndexRequest',
};

/// Descriptor for `GetFearGreedIndexRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFearGreedIndexRequestDescriptor =
    $convert.base64Decode('ChhHZXRGZWFyR3JlZWRJbmRleFJlcXVlc3Q=');

@$core.Deprecated('Use fearGreedEntryDescriptor instead')
const FearGreedEntry$json = {
  '1': 'FearGreedEntry',
  '2': [
    {'1': 'value', '3': 1, '4': 1, '5': 5, '10': 'value'},
    {'1': 'classification', '3': 2, '4': 1, '5': 9, '10': 'classification'},
    {
      '1': 'timestamp',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'timestamp'
    },
  ],
};

/// Descriptor for `FearGreedEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List fearGreedEntryDescriptor = $convert.base64Decode(
    'Cg5GZWFyR3JlZWRFbnRyeRIUCgV2YWx1ZRgBIAEoBVIFdmFsdWUSJgoOY2xhc3NpZmljYXRpb2'
    '4YAiABKAlSDmNsYXNzaWZpY2F0aW9uEjgKCXRpbWVzdGFtcBgDIAEoCzIaLmdvb2dsZS5wcm90'
    'b2J1Zi5UaW1lc3RhbXBSCXRpbWVzdGFtcA==');

@$core.Deprecated('Use getFearGreedIndexResponseDescriptor instead')
const GetFearGreedIndexResponse$json = {
  '1': 'GetFearGreedIndexResponse',
  '2': [
    {
      '1': 'current',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.FearGreedEntry',
      '10': 'current'
    },
    {
      '1': 'history',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pb.FearGreedEntry',
      '10': 'history'
    },
  ],
};

/// Descriptor for `GetFearGreedIndexResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFearGreedIndexResponseDescriptor = $convert.base64Decode(
    'ChlHZXRGZWFyR3JlZWRJbmRleFJlc3BvbnNlEiwKB2N1cnJlbnQYASABKAsyEi5wYi5GZWFyR3'
    'JlZWRFbnRyeVIHY3VycmVudBIsCgdoaXN0b3J5GAIgAygLMhIucGIuRmVhckdyZWVkRW50cnlS'
    'B2hpc3Rvcnk=');

@$core.Deprecated('Use priceAlertDescriptor instead')
const PriceAlert$json = {
  '1': 'PriceAlert',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'crypto_symbol', '3': 3, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'target_price', '3': 4, '4': 1, '5': 1, '10': 'targetPrice'},
    {'1': 'direction', '3': 5, '4': 1, '5': 9, '10': 'direction'},
    {'1': 'fiat_currency', '3': 6, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'is_active', '3': 7, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'is_triggered', '3': 8, '4': 1, '5': 8, '10': 'isTriggered'},
    {
      '1': 'created_at',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'triggered_at',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'triggeredAt'
    },
  ],
};

/// Descriptor for `PriceAlert`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List priceAlertDescriptor = $convert.base64Decode(
    'CgpQcmljZUFsZXJ0Eg4KAmlkGAEgASgJUgJpZBIbCgljcnlwdG9faWQYAiABKAlSCGNyeXB0b0'
    'lkEiMKDWNyeXB0b19zeW1ib2wYAyABKAlSDGNyeXB0b1N5bWJvbBIhCgx0YXJnZXRfcHJpY2UY'
    'BCABKAFSC3RhcmdldFByaWNlEhwKCWRpcmVjdGlvbhgFIAEoCVIJZGlyZWN0aW9uEiMKDWZpYX'
    'RfY3VycmVuY3kYBiABKAlSDGZpYXRDdXJyZW5jeRIbCglpc19hY3RpdmUYByABKAhSCGlzQWN0'
    'aXZlEiEKDGlzX3RyaWdnZXJlZBgIIAEoCFILaXNUcmlnZ2VyZWQSOQoKY3JlYXRlZF9hdBgJIA'
    'EoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCWNyZWF0ZWRBdBI9Cgx0cmlnZ2VyZWRf'
    'YXQYCiABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgt0cmlnZ2VyZWRBdA==');

@$core.Deprecated('Use createPriceAlertRequestDescriptor instead')
const CreatePriceAlertRequest$json = {
  '1': 'CreatePriceAlertRequest',
  '2': [
    {'1': 'crypto_id', '3': 1, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'target_price', '3': 2, '4': 1, '5': 1, '10': 'targetPrice'},
    {'1': 'direction', '3': 3, '4': 1, '5': 9, '10': 'direction'},
    {'1': 'fiat_currency', '3': 4, '4': 1, '5': 9, '10': 'fiatCurrency'},
  ],
};

/// Descriptor for `CreatePriceAlertRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createPriceAlertRequestDescriptor = $convert.base64Decode(
    'ChdDcmVhdGVQcmljZUFsZXJ0UmVxdWVzdBIbCgljcnlwdG9faWQYASABKAlSCGNyeXB0b0lkEi'
    'EKDHRhcmdldF9wcmljZRgCIAEoAVILdGFyZ2V0UHJpY2USHAoJZGlyZWN0aW9uGAMgASgJUglk'
    'aXJlY3Rpb24SIwoNZmlhdF9jdXJyZW5jeRgEIAEoCVIMZmlhdEN1cnJlbmN5');

@$core.Deprecated('Use createPriceAlertResponseDescriptor instead')
const CreatePriceAlertResponse$json = {
  '1': 'CreatePriceAlertResponse',
  '2': [
    {
      '1': 'alert',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.PriceAlert',
      '10': 'alert'
    },
  ],
};

/// Descriptor for `CreatePriceAlertResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createPriceAlertResponseDescriptor =
    $convert.base64Decode(
        'ChhDcmVhdGVQcmljZUFsZXJ0UmVzcG9uc2USJAoFYWxlcnQYASABKAsyDi5wYi5QcmljZUFsZX'
        'J0UgVhbGVydA==');

@$core.Deprecated('Use getPriceAlertsRequestDescriptor instead')
const GetPriceAlertsRequest$json = {
  '1': 'GetPriceAlertsRequest',
  '2': [
    {'1': 'active_only', '3': 1, '4': 1, '5': 8, '10': 'activeOnly'},
  ],
};

/// Descriptor for `GetPriceAlertsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPriceAlertsRequestDescriptor = $convert.base64Decode(
    'ChVHZXRQcmljZUFsZXJ0c1JlcXVlc3QSHwoLYWN0aXZlX29ubHkYASABKAhSCmFjdGl2ZU9ubH'
    'k=');

@$core.Deprecated('Use getPriceAlertsResponseDescriptor instead')
const GetPriceAlertsResponse$json = {
  '1': 'GetPriceAlertsResponse',
  '2': [
    {
      '1': 'alerts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.PriceAlert',
      '10': 'alerts'
    },
  ],
};

/// Descriptor for `GetPriceAlertsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPriceAlertsResponseDescriptor =
    $convert.base64Decode(
        'ChZHZXRQcmljZUFsZXJ0c1Jlc3BvbnNlEiYKBmFsZXJ0cxgBIAMoCzIOLnBiLlByaWNlQWxlcn'
        'RSBmFsZXJ0cw==');

@$core.Deprecated('Use deletePriceAlertRequestDescriptor instead')
const DeletePriceAlertRequest$json = {
  '1': 'DeletePriceAlertRequest',
  '2': [
    {'1': 'alert_id', '3': 1, '4': 1, '5': 9, '10': 'alertId'},
  ],
};

/// Descriptor for `DeletePriceAlertRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePriceAlertRequestDescriptor =
    $convert.base64Decode(
        'ChdEZWxldGVQcmljZUFsZXJ0UmVxdWVzdBIZCghhbGVydF9pZBgBIAEoCVIHYWxlcnRJZA==');

@$core.Deprecated('Use deletePriceAlertResponseDescriptor instead')
const DeletePriceAlertResponse$json = {
  '1': 'DeletePriceAlertResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `DeletePriceAlertResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deletePriceAlertResponseDescriptor =
    $convert.base64Decode(
        'ChhEZWxldGVQcmljZUFsZXJ0UmVzcG9uc2USGAoHc3VjY2VzcxgBIAEoCFIHc3VjY2Vzcw==');

@$core.Deprecated('Use savedCryptoAddressDescriptor instead')
const SavedCryptoAddress$json = {
  '1': 'SavedCryptoAddress',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'label', '3': 2, '4': 1, '5': 9, '10': 'label'},
    {'1': 'currency', '3': 3, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 4, '4': 1, '5': 9, '10': 'network'},
    {'1': 'address', '3': 5, '4': 1, '5': 9, '10': 'address'},
    {'1': 'destination_tag', '3': 6, '4': 1, '5': 9, '10': 'destinationTag'},
    {'1': 'use_count', '3': 7, '4': 1, '5': 5, '10': 'useCount'},
    {
      '1': 'last_used_at',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'lastUsedAt'
    },
    {
      '1': 'created_at',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
  ],
};

/// Descriptor for `SavedCryptoAddress`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List savedCryptoAddressDescriptor = $convert.base64Decode(
    'ChJTYXZlZENyeXB0b0FkZHJlc3MSDgoCaWQYASABKAlSAmlkEhQKBWxhYmVsGAIgASgJUgVsYW'
    'JlbBIaCghjdXJyZW5jeRgDIAEoCVIIY3VycmVuY3kSGAoHbmV0d29yaxgEIAEoCVIHbmV0d29y'
    'axIYCgdhZGRyZXNzGAUgASgJUgdhZGRyZXNzEicKD2Rlc3RpbmF0aW9uX3RhZxgGIAEoCVIOZG'
    'VzdGluYXRpb25UYWcSGwoJdXNlX2NvdW50GAcgASgFUgh1c2VDb3VudBI8CgxsYXN0X3VzZWRf'
    'YXQYCCABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgpsYXN0VXNlZEF0EjkKCmNyZW'
    'F0ZWRfYXQYCSABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgljcmVhdGVkQXQ=');

@$core.Deprecated('Use saveCryptoAddressRequestDescriptor instead')
const SaveCryptoAddressRequest$json = {
  '1': 'SaveCryptoAddressRequest',
  '2': [
    {'1': 'label', '3': 1, '4': 1, '5': 9, '10': 'label'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 3, '4': 1, '5': 9, '10': 'network'},
    {'1': 'address', '3': 4, '4': 1, '5': 9, '10': 'address'},
    {'1': 'destination_tag', '3': 5, '4': 1, '5': 9, '10': 'destinationTag'},
  ],
};

/// Descriptor for `SaveCryptoAddressRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveCryptoAddressRequestDescriptor = $convert.base64Decode(
    'ChhTYXZlQ3J5cHRvQWRkcmVzc1JlcXVlc3QSFAoFbGFiZWwYASABKAlSBWxhYmVsEhoKCGN1cn'
    'JlbmN5GAIgASgJUghjdXJyZW5jeRIYCgduZXR3b3JrGAMgASgJUgduZXR3b3JrEhgKB2FkZHJl'
    'c3MYBCABKAlSB2FkZHJlc3MSJwoPZGVzdGluYXRpb25fdGFnGAUgASgJUg5kZXN0aW5hdGlvbl'
    'RhZw==');

@$core.Deprecated('Use saveCryptoAddressResponseDescriptor instead')
const SaveCryptoAddressResponse$json = {
  '1': 'SaveCryptoAddressResponse',
  '2': [
    {
      '1': 'address',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.SavedCryptoAddress',
      '10': 'address'
    },
  ],
};

/// Descriptor for `SaveCryptoAddressResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List saveCryptoAddressResponseDescriptor =
    $convert.base64Decode(
        'ChlTYXZlQ3J5cHRvQWRkcmVzc1Jlc3BvbnNlEjAKB2FkZHJlc3MYASABKAsyFi5wYi5TYXZlZE'
        'NyeXB0b0FkZHJlc3NSB2FkZHJlc3M=');

@$core.Deprecated('Use getSavedCryptoAddressesRequestDescriptor instead')
const GetSavedCryptoAddressesRequest$json = {
  '1': 'GetSavedCryptoAddressesRequest',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 2, '4': 1, '5': 9, '10': 'network'},
  ],
};

/// Descriptor for `GetSavedCryptoAddressesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSavedCryptoAddressesRequestDescriptor =
    $convert.base64Decode(
        'Ch5HZXRTYXZlZENyeXB0b0FkZHJlc3Nlc1JlcXVlc3QSGgoIY3VycmVuY3kYASABKAlSCGN1cn'
        'JlbmN5EhgKB25ldHdvcmsYAiABKAlSB25ldHdvcms=');

@$core.Deprecated('Use getSavedCryptoAddressesResponseDescriptor instead')
const GetSavedCryptoAddressesResponse$json = {
  '1': 'GetSavedCryptoAddressesResponse',
  '2': [
    {
      '1': 'addresses',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.SavedCryptoAddress',
      '10': 'addresses'
    },
  ],
};

/// Descriptor for `GetSavedCryptoAddressesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSavedCryptoAddressesResponseDescriptor =
    $convert.base64Decode(
        'Ch9HZXRTYXZlZENyeXB0b0FkZHJlc3Nlc1Jlc3BvbnNlEjQKCWFkZHJlc3NlcxgBIAMoCzIWLn'
        'BiLlNhdmVkQ3J5cHRvQWRkcmVzc1IJYWRkcmVzc2Vz');

@$core.Deprecated('Use deleteSavedCryptoAddressRequestDescriptor instead')
const DeleteSavedCryptoAddressRequest$json = {
  '1': 'DeleteSavedCryptoAddressRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `DeleteSavedCryptoAddressRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteSavedCryptoAddressRequestDescriptor =
    $convert.base64Decode(
        'Ch9EZWxldGVTYXZlZENyeXB0b0FkZHJlc3NSZXF1ZXN0Eg4KAmlkGAEgASgJUgJpZA==');

@$core.Deprecated('Use deleteSavedCryptoAddressResponseDescriptor instead')
const DeleteSavedCryptoAddressResponse$json = {
  '1': 'DeleteSavedCryptoAddressResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `DeleteSavedCryptoAddressResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteSavedCryptoAddressResponseDescriptor =
    $convert.base64Decode(
        'CiBEZWxldGVTYXZlZENyeXB0b0FkZHJlc3NSZXNwb25zZRIYCgdzdWNjZXNzGAEgASgIUgdzdW'
        'NjZXNz');

@$core.Deprecated('Use feeTierDescriptor instead')
const FeeTier$json = {
  '1': 'FeeTier',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'crypto_id', '3': 3, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'min_amount', '3': 4, '4': 1, '5': 1, '10': 'minAmount'},
    {'1': 'max_amount', '3': 5, '4': 1, '5': 1, '10': 'maxAmount'},
    {'1': 'fee_percentage', '3': 6, '4': 1, '5': 1, '10': 'feePercentage'},
    {'1': 'is_active', '3': 7, '4': 1, '5': 8, '10': 'isActive'},
  ],
};

/// Descriptor for `FeeTier`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List feeTierDescriptor = $convert.base64Decode(
    'CgdGZWVUaWVyEg4KAmlkGAEgASgJUgJpZBIaCghjdXJyZW5jeRgCIAEoCVIIY3VycmVuY3kSGw'
    'oJY3J5cHRvX2lkGAMgASgJUghjcnlwdG9JZBIdCgptaW5fYW1vdW50GAQgASgBUgltaW5BbW91'
    'bnQSHQoKbWF4X2Ftb3VudBgFIAEoAVIJbWF4QW1vdW50EiUKDmZlZV9wZXJjZW50YWdlGAYgAS'
    'gBUg1mZWVQZXJjZW50YWdlEhsKCWlzX2FjdGl2ZRgHIAEoCFIIaXNBY3RpdmU=');

@$core.Deprecated('Use getFeeTiersRequestDescriptor instead')
const GetFeeTiersRequest$json = {
  '1': 'GetFeeTiersRequest',
};

/// Descriptor for `GetFeeTiersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFeeTiersRequestDescriptor =
    $convert.base64Decode('ChJHZXRGZWVUaWVyc1JlcXVlc3Q=');

@$core.Deprecated('Use getFeeTiersResponseDescriptor instead')
const GetFeeTiersResponse$json = {
  '1': 'GetFeeTiersResponse',
  '2': [
    {'1': 'tiers', '3': 1, '4': 3, '5': 11, '6': '.pb.FeeTier', '10': 'tiers'},
  ],
};

/// Descriptor for `GetFeeTiersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFeeTiersResponseDescriptor = $convert.base64Decode(
    'ChNHZXRGZWVUaWVyc1Jlc3BvbnNlEiEKBXRpZXJzGAEgAygLMgsucGIuRmVlVGllclIFdGllcn'
    'M=');

@$core.Deprecated('Use createFeeTierRequestDescriptor instead')
const CreateFeeTierRequest$json = {
  '1': 'CreateFeeTierRequest',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'crypto_id', '3': 2, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'min_amount', '3': 3, '4': 1, '5': 1, '10': 'minAmount'},
    {'1': 'max_amount', '3': 4, '4': 1, '5': 1, '10': 'maxAmount'},
    {'1': 'fee_percentage', '3': 5, '4': 1, '5': 1, '10': 'feePercentage'},
  ],
};

/// Descriptor for `CreateFeeTierRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createFeeTierRequestDescriptor = $convert.base64Decode(
    'ChRDcmVhdGVGZWVUaWVyUmVxdWVzdBIaCghjdXJyZW5jeRgBIAEoCVIIY3VycmVuY3kSGwoJY3'
    'J5cHRvX2lkGAIgASgJUghjcnlwdG9JZBIdCgptaW5fYW1vdW50GAMgASgBUgltaW5BbW91bnQS'
    'HQoKbWF4X2Ftb3VudBgEIAEoAVIJbWF4QW1vdW50EiUKDmZlZV9wZXJjZW50YWdlGAUgASgBUg'
    '1mZWVQZXJjZW50YWdl');

@$core.Deprecated('Use createFeeTierResponseDescriptor instead')
const CreateFeeTierResponse$json = {
  '1': 'CreateFeeTierResponse',
  '2': [
    {'1': 'tier', '3': 1, '4': 1, '5': 11, '6': '.pb.FeeTier', '10': 'tier'},
  ],
};

/// Descriptor for `CreateFeeTierResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createFeeTierResponseDescriptor = $convert.base64Decode(
    'ChVDcmVhdGVGZWVUaWVyUmVzcG9uc2USHwoEdGllchgBIAEoCzILLnBiLkZlZVRpZXJSBHRpZX'
    'I=');

@$core.Deprecated('Use updateFeeTierRequestDescriptor instead')
const UpdateFeeTierRequest$json = {
  '1': 'UpdateFeeTierRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'fee_percentage', '3': 2, '4': 1, '5': 1, '10': 'feePercentage'},
    {'1': 'is_active', '3': 3, '4': 1, '5': 8, '10': 'isActive'},
  ],
};

/// Descriptor for `UpdateFeeTierRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateFeeTierRequestDescriptor = $convert.base64Decode(
    'ChRVcGRhdGVGZWVUaWVyUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSJQoOZmVlX3BlcmNlbnRhZ2'
    'UYAiABKAFSDWZlZVBlcmNlbnRhZ2USGwoJaXNfYWN0aXZlGAMgASgIUghpc0FjdGl2ZQ==');

@$core.Deprecated('Use updateFeeTierResponseDescriptor instead')
const UpdateFeeTierResponse$json = {
  '1': 'UpdateFeeTierResponse',
  '2': [
    {'1': 'tier', '3': 1, '4': 1, '5': 11, '6': '.pb.FeeTier', '10': 'tier'},
  ],
};

/// Descriptor for `UpdateFeeTierResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateFeeTierResponseDescriptor = $convert.base64Decode(
    'ChVVcGRhdGVGZWVUaWVyUmVzcG9uc2USHwoEdGllchgBIAEoCzILLnBiLkZlZVRpZXJSBHRpZX'
    'I=');

@$core.Deprecated('Use deleteFeeTierRequestDescriptor instead')
const DeleteFeeTierRequest$json = {
  '1': 'DeleteFeeTierRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `DeleteFeeTierRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteFeeTierRequestDescriptor = $convert
    .base64Decode('ChREZWxldGVGZWVUaWVyUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use deleteFeeTierResponseDescriptor instead')
const DeleteFeeTierResponse$json = {
  '1': 'DeleteFeeTierResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `DeleteFeeTierResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteFeeTierResponseDescriptor =
    $convert.base64Decode(
        'ChVEZWxldGVGZWVUaWVyUmVzcG9uc2USGAoHc3VjY2VzcxgBIAEoCFIHc3VjY2Vzcw==');

@$core.Deprecated('Use runReconciliationRequestDescriptor instead')
const RunReconciliationRequest$json = {
  '1': 'RunReconciliationRequest',
  '2': [
    {'1': 'triggered_by', '3': 1, '4': 1, '5': 9, '10': 'triggeredBy'},
  ],
};

/// Descriptor for `RunReconciliationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List runReconciliationRequestDescriptor =
    $convert.base64Decode(
        'ChhSdW5SZWNvbmNpbGlhdGlvblJlcXVlc3QSIQoMdHJpZ2dlcmVkX2J5GAEgASgJUgt0cmlnZ2'
        'VyZWRCeQ==');

@$core.Deprecated('Use reconciliationResultDescriptor instead')
const ReconciliationResult$json = {
  '1': 'ReconciliationResult',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'date', '3': 2, '4': 1, '5': 9, '10': 'date'},
    {
      '1': 'expired_holds_released',
      '3': 3,
      '4': 1,
      '5': 5,
      '10': 'expiredHoldsReleased'
    },
    {
      '1': 'stuck_transactions_found',
      '3': 4,
      '4': 1,
      '5': 5,
      '10': 'stuckTransactionsFound'
    },
    {
      '1': 'failed_outbox_count',
      '3': 5,
      '4': 1,
      '5': 5,
      '10': 'failedOutboxCount'
    },
    {'1': 'status', '3': 6, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'created_at',
      '3': 7,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
  ],
};

/// Descriptor for `ReconciliationResult`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reconciliationResultDescriptor = $convert.base64Decode(
    'ChRSZWNvbmNpbGlhdGlvblJlc3VsdBIOCgJpZBgBIAEoCVICaWQSEgoEZGF0ZRgCIAEoCVIEZG'
    'F0ZRI0ChZleHBpcmVkX2hvbGRzX3JlbGVhc2VkGAMgASgFUhRleHBpcmVkSG9sZHNSZWxlYXNl'
    'ZBI4ChhzdHVja190cmFuc2FjdGlvbnNfZm91bmQYBCABKAVSFnN0dWNrVHJhbnNhY3Rpb25zRm'
    '91bmQSLgoTZmFpbGVkX291dGJveF9jb3VudBgFIAEoBVIRZmFpbGVkT3V0Ym94Q291bnQSFgoG'
    'c3RhdHVzGAYgASgJUgZzdGF0dXMSOQoKY3JlYXRlZF9hdBgHIAEoCzIaLmdvb2dsZS5wcm90b2'
    'J1Zi5UaW1lc3RhbXBSCWNyZWF0ZWRBdA==');

@$core.Deprecated('Use getReconciliationLogsRequestDescriptor instead')
const GetReconciliationLogsRequest$json = {
  '1': 'GetReconciliationLogsRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `GetReconciliationLogsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getReconciliationLogsRequestDescriptor =
    $convert.base64Decode(
        'ChxHZXRSZWNvbmNpbGlhdGlvbkxvZ3NSZXF1ZXN0EhQKBWxpbWl0GAEgASgFUgVsaW1pdA==');

@$core.Deprecated('Use getReconciliationLogsResponseDescriptor instead')
const GetReconciliationLogsResponse$json = {
  '1': 'GetReconciliationLogsResponse',
  '2': [
    {
      '1': 'logs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.ReconciliationResult',
      '10': 'logs'
    },
  ],
};

/// Descriptor for `GetReconciliationLogsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getReconciliationLogsResponseDescriptor =
    $convert.base64Decode(
        'Ch1HZXRSZWNvbmNpbGlhdGlvbkxvZ3NSZXNwb25zZRIsCgRsb2dzGAEgAygLMhgucGIuUmVjb2'
        '5jaWxpYXRpb25SZXN1bHRSBGxvZ3M=');

@$core.Deprecated('Use sagaStepDetailDescriptor instead')
const SagaStepDetail$json = {
  '1': 'SagaStepDetail',
  '2': [
    {'1': 'name', '3': 1, '4': 1, '5': 9, '10': 'name'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'started_at',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'startedAt'
    },
    {
      '1': 'completed_at',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'completedAt'
    },
    {'1': 'error', '3': 5, '4': 1, '5': 9, '10': 'error'},
  ],
};

/// Descriptor for `SagaStepDetail`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List sagaStepDetailDescriptor = $convert.base64Decode(
    'Cg5TYWdhU3RlcERldGFpbBISCgRuYW1lGAEgASgJUgRuYW1lEhYKBnN0YXR1cxgCIAEoCVIGc3'
    'RhdHVzEjkKCnN0YXJ0ZWRfYXQYAyABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUglz'
    'dGFydGVkQXQSPQoMY29tcGxldGVkX2F0GAQgASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdG'
    'FtcFILY29tcGxldGVkQXQSFAoFZXJyb3IYBSABKAlSBWVycm9y');

@$core.Deprecated('Use getTransactionDetailRequestDescriptor instead')
const GetTransactionDetailRequest$json = {
  '1': 'GetTransactionDetailRequest',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
  ],
};

/// Descriptor for `GetTransactionDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTransactionDetailRequestDescriptor =
    $convert.base64Decode(
        'ChtHZXRUcmFuc2FjdGlvbkRldGFpbFJlcXVlc3QSJQoOdHJhbnNhY3Rpb25faWQYASABKAlSDX'
        'RyYW5zYWN0aW9uSWQ=');

@$core.Deprecated('Use getTransactionDetailResponseDescriptor instead')
const GetTransactionDetailResponse$json = {
  '1': 'GetTransactionDetailResponse',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'account_id', '3': 3, '4': 1, '5': 9, '10': 'accountId'},
    {'1': 'type', '3': 4, '4': 1, '5': 9, '10': 'type'},
    {'1': 'crypto_id', '3': 5, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'crypto_symbol', '3': 6, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'amount', '3': 7, '4': 1, '5': 1, '10': 'amount'},
    {'1': 'fiat_value', '3': 8, '4': 1, '5': 1, '10': 'fiatValue'},
    {'1': 'fiat_currency', '3': 9, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'fee', '3': 10, '4': 1, '5': 1, '10': 'fee'},
    {'1': 'exchange_rate', '3': 11, '4': 1, '5': 1, '10': 'exchangeRate'},
    {'1': 'status', '3': 12, '4': 1, '5': 9, '10': 'status'},
    {'1': 'saga_id', '3': 13, '4': 1, '5': 9, '10': 'sagaId'},
    {'1': 'hold_id', '3': 14, '4': 1, '5': 9, '10': 'holdId'},
    {
      '1': 'provider_order_id',
      '3': 15,
      '4': 1,
      '5': 9,
      '10': 'providerOrderId'
    },
    {'1': 'idempotency_key', '3': 16, '4': 1, '5': 9, '10': 'idempotencyKey'},
    {
      '1': 'saga_steps',
      '3': 17,
      '4': 3,
      '5': 11,
      '6': '.pb.SagaStepDetail',
      '10': 'sagaSteps'
    },
    {
      '1': 'created_at',
      '3': 18,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'updated_at',
      '3': 19,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'updatedAt'
    },
  ],
};

/// Descriptor for `GetTransactionDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTransactionDetailResponseDescriptor = $convert.base64Decode(
    'ChxHZXRUcmFuc2FjdGlvbkRldGFpbFJlc3BvbnNlEg4KAmlkGAEgASgJUgJpZBIXCgd1c2VyX2'
    'lkGAIgASgJUgZ1c2VySWQSHQoKYWNjb3VudF9pZBgDIAEoCVIJYWNjb3VudElkEhIKBHR5cGUY'
    'BCABKAlSBHR5cGUSGwoJY3J5cHRvX2lkGAUgASgJUghjcnlwdG9JZBIjCg1jcnlwdG9fc3ltYm'
    '9sGAYgASgJUgxjcnlwdG9TeW1ib2wSFgoGYW1vdW50GAcgASgBUgZhbW91bnQSHQoKZmlhdF92'
    'YWx1ZRgIIAEoAVIJZmlhdFZhbHVlEiMKDWZpYXRfY3VycmVuY3kYCSABKAlSDGZpYXRDdXJyZW'
    '5jeRIQCgNmZWUYCiABKAFSA2ZlZRIjCg1leGNoYW5nZV9yYXRlGAsgASgBUgxleGNoYW5nZVJh'
    'dGUSFgoGc3RhdHVzGAwgASgJUgZzdGF0dXMSFwoHc2FnYV9pZBgNIAEoCVIGc2FnYUlkEhcKB2'
    'hvbGRfaWQYDiABKAlSBmhvbGRJZBIqChFwcm92aWRlcl9vcmRlcl9pZBgPIAEoCVIPcHJvdmlk'
    'ZXJPcmRlcklkEicKD2lkZW1wb3RlbmN5X2tleRgQIAEoCVIOaWRlbXBvdGVuY3lLZXkSMQoKc2'
    'FnYV9zdGVwcxgRIAMoCzISLnBiLlNhZ2FTdGVwRGV0YWlsUglzYWdhU3RlcHMSOQoKY3JlYXRl'
    'ZF9hdBgSIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCWNyZWF0ZWRBdBI5Cgp1cG'
    'RhdGVkX2F0GBMgASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcFIJdXBkYXRlZEF0');

@$core.Deprecated('Use retryTransactionRequestDescriptor instead')
const RetryTransactionRequest$json = {
  '1': 'RetryTransactionRequest',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'admin_user_id', '3': 2, '4': 1, '5': 9, '10': 'adminUserId'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `RetryTransactionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List retryTransactionRequestDescriptor = $convert.base64Decode(
    'ChdSZXRyeVRyYW5zYWN0aW9uUmVxdWVzdBIlCg50cmFuc2FjdGlvbl9pZBgBIAEoCVINdHJhbn'
    'NhY3Rpb25JZBIiCg1hZG1pbl91c2VyX2lkGAIgASgJUgthZG1pblVzZXJJZBIWCgZyZWFzb24Y'
    'AyABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use retryTransactionResponseDescriptor instead')
const RetryTransactionResponse$json = {
  '1': 'RetryTransactionResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {'1': 'new_saga_id', '3': 3, '4': 1, '5': 9, '10': 'newSagaId'},
  ],
};

/// Descriptor for `RetryTransactionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List retryTransactionResponseDescriptor = $convert.base64Decode(
    'ChhSZXRyeVRyYW5zYWN0aW9uUmVzcG9uc2USGAoHc3VjY2VzcxgBIAEoCFIHc3VjY2VzcxIYCg'
    'dtZXNzYWdlGAIgASgJUgdtZXNzYWdlEh4KC25ld19zYWdhX2lkGAMgASgJUgluZXdTYWdhSWQ=');

@$core.Deprecated('Use reverseTransactionRequestDescriptor instead')
const ReverseTransactionRequest$json = {
  '1': 'ReverseTransactionRequest',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'admin_user_id', '3': 2, '4': 1, '5': 9, '10': 'adminUserId'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `ReverseTransactionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reverseTransactionRequestDescriptor = $convert.base64Decode(
    'ChlSZXZlcnNlVHJhbnNhY3Rpb25SZXF1ZXN0EiUKDnRyYW5zYWN0aW9uX2lkGAEgASgJUg10cm'
    'Fuc2FjdGlvbklkEiIKDWFkbWluX3VzZXJfaWQYAiABKAlSC2FkbWluVXNlcklkEhYKBnJlYXNv'
    'bhgDIAEoCVIGcmVhc29u');

@$core.Deprecated('Use reverseTransactionResponseDescriptor instead')
const ReverseTransactionResponse$json = {
  '1': 'ReverseTransactionResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
    {
      '1': 'reversal_reference',
      '3': 3,
      '4': 1,
      '5': 9,
      '10': 'reversalReference'
    },
  ],
};

/// Descriptor for `ReverseTransactionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List reverseTransactionResponseDescriptor =
    $convert.base64Decode(
        'ChpSZXZlcnNlVHJhbnNhY3Rpb25SZXNwb25zZRIYCgdzdWNjZXNzGAEgASgIUgdzdWNjZXNzEh'
        'gKB21lc3NhZ2UYAiABKAlSB21lc3NhZ2USLQoScmV2ZXJzYWxfcmVmZXJlbmNlGAMgASgJUhFy'
        'ZXZlcnNhbFJlZmVyZW5jZQ==');

@$core.Deprecated('Use getUserCryptoAuditTrailRequestDescriptor instead')
const GetUserCryptoAuditTrailRequest$json = {
  '1': 'GetUserCryptoAuditTrailRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'type_filter', '3': 4, '4': 1, '5': 9, '10': 'typeFilter'},
    {'1': 'status_filter', '3': 5, '4': 1, '5': 9, '10': 'statusFilter'},
  ],
};

/// Descriptor for `GetUserCryptoAuditTrailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserCryptoAuditTrailRequestDescriptor =
    $convert.base64Decode(
        'Ch5HZXRVc2VyQ3J5cHRvQXVkaXRUcmFpbFJlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlck'
        'lkEhIKBHBhZ2UYAiABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYAyABKAVSB3BlclBhZ2USHwoLdHlw'
        'ZV9maWx0ZXIYBCABKAlSCnR5cGVGaWx0ZXISIwoNc3RhdHVzX2ZpbHRlchgFIAEoCVIMc3RhdH'
        'VzRmlsdGVy');

@$core.Deprecated('Use getUserCryptoAuditTrailResponseDescriptor instead')
const GetUserCryptoAuditTrailResponse$json = {
  '1': 'GetUserCryptoAuditTrailResponse',
  '2': [
    {
      '1': 'transactions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoTransaction',
      '10': 'transactions'
    },
    {
      '1': 'pagination',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pb.CryptoPaginationInfo',
      '10': 'pagination'
    },
  ],
};

/// Descriptor for `GetUserCryptoAuditTrailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserCryptoAuditTrailResponseDescriptor =
    $convert.base64Decode(
        'Ch9HZXRVc2VyQ3J5cHRvQXVkaXRUcmFpbFJlc3BvbnNlEjkKDHRyYW5zYWN0aW9ucxgBIAMoCz'
        'IVLnBiLkNyeXB0b1RyYW5zYWN0aW9uUgx0cmFuc2FjdGlvbnMSOAoKcGFnaW5hdGlvbhgCIAEo'
        'CzIYLnBiLkNyeXB0b1BhZ2luYXRpb25JbmZvUgpwYWdpbmF0aW9u');

@$core.Deprecated('Use setTradingSuspensionRequestDescriptor instead')
const SetTradingSuspensionRequest$json = {
  '1': 'SetTradingSuspensionRequest',
  '2': [
    {'1': 'is_suspended', '3': 1, '4': 1, '5': 8, '10': 'isSuspended'},
    {'1': 'admin_user_id', '3': 2, '4': 1, '5': 9, '10': 'adminUserId'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `SetTradingSuspensionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setTradingSuspensionRequestDescriptor =
    $convert.base64Decode(
        'ChtTZXRUcmFkaW5nU3VzcGVuc2lvblJlcXVlc3QSIQoMaXNfc3VzcGVuZGVkGAEgASgIUgtpc1'
        'N1c3BlbmRlZBIiCg1hZG1pbl91c2VyX2lkGAIgASgJUgthZG1pblVzZXJJZBIWCgZyZWFzb24Y'
        'AyABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use setTradingSuspensionResponseDescriptor instead')
const SetTradingSuspensionResponse$json = {
  '1': 'SetTradingSuspensionResponse',
  '2': [
    {'1': 'is_suspended', '3': 1, '4': 1, '5': 8, '10': 'isSuspended'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `SetTradingSuspensionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setTradingSuspensionResponseDescriptor =
    $convert.base64Decode(
        'ChxTZXRUcmFkaW5nU3VzcGVuc2lvblJlc3BvbnNlEiEKDGlzX3N1c3BlbmRlZBgBIAEoCFILaX'
        'NTdXNwZW5kZWQSGAoHbWVzc2FnZRgCIAEoCVIHbWVzc2FnZQ==');

@$core.Deprecated('Use getTradingSuspensionRequestDescriptor instead')
const GetTradingSuspensionRequest$json = {
  '1': 'GetTradingSuspensionRequest',
};

/// Descriptor for `GetTradingSuspensionRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTradingSuspensionRequestDescriptor =
    $convert.base64Decode('ChtHZXRUcmFkaW5nU3VzcGVuc2lvblJlcXVlc3Q=');

@$core.Deprecated('Use getTradingSuspensionResponseDescriptor instead')
const GetTradingSuspensionResponse$json = {
  '1': 'GetTradingSuspensionResponse',
  '2': [
    {'1': 'is_suspended', '3': 1, '4': 1, '5': 8, '10': 'isSuspended'},
    {'1': 'suspended_by', '3': 2, '4': 1, '5': 9, '10': 'suspendedBy'},
    {'1': 'reason', '3': 3, '4': 1, '5': 9, '10': 'reason'},
    {
      '1': 'suspended_at',
      '3': 4,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'suspendedAt'
    },
  ],
};

/// Descriptor for `GetTradingSuspensionResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getTradingSuspensionResponseDescriptor = $convert.base64Decode(
    'ChxHZXRUcmFkaW5nU3VzcGVuc2lvblJlc3BvbnNlEiEKDGlzX3N1c3BlbmRlZBgBIAEoCFILaX'
    'NTdXNwZW5kZWQSIQoMc3VzcGVuZGVkX2J5GAIgASgJUgtzdXNwZW5kZWRCeRIWCgZyZWFzb24Y'
    'AyABKAlSBnJlYXNvbhI9CgxzdXNwZW5kZWRfYXQYBCABKAsyGi5nb29nbGUucHJvdG9idWYuVG'
    'ltZXN0YW1wUgtzdXNwZW5kZWRBdA==');

@$core.Deprecated('Use setUserCryptoFreezeRequestDescriptor instead')
const SetUserCryptoFreezeRequest$json = {
  '1': 'SetUserCryptoFreezeRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'is_frozen', '3': 2, '4': 1, '5': 8, '10': 'isFrozen'},
    {'1': 'admin_user_id', '3': 3, '4': 1, '5': 9, '10': 'adminUserId'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `SetUserCryptoFreezeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setUserCryptoFreezeRequestDescriptor =
    $convert.base64Decode(
        'ChpTZXRVc2VyQ3J5cHRvRnJlZXplUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSGw'
        'oJaXNfZnJvemVuGAIgASgIUghpc0Zyb3plbhIiCg1hZG1pbl91c2VyX2lkGAMgASgJUgthZG1p'
        'blVzZXJJZBIWCgZyZWFzb24YBCABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use setUserCryptoFreezeResponseDescriptor instead')
const SetUserCryptoFreezeResponse$json = {
  '1': 'SetUserCryptoFreezeResponse',
  '2': [
    {'1': 'is_frozen', '3': 1, '4': 1, '5': 8, '10': 'isFrozen'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `SetUserCryptoFreezeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setUserCryptoFreezeResponseDescriptor =
    $convert.base64Decode(
        'ChtTZXRVc2VyQ3J5cHRvRnJlZXplUmVzcG9uc2USGwoJaXNfZnJvemVuGAEgASgIUghpc0Zyb3'
        'plbhIYCgdtZXNzYWdlGAIgASgJUgdtZXNzYWdl');

@$core.Deprecated('Use getUserCryptoFreezeRequestDescriptor instead')
const GetUserCryptoFreezeRequest$json = {
  '1': 'GetUserCryptoFreezeRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GetUserCryptoFreezeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserCryptoFreezeRequestDescriptor =
    $convert.base64Decode(
        'ChpHZXRVc2VyQ3J5cHRvRnJlZXplUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQ=');

@$core.Deprecated('Use getUserCryptoFreezeResponseDescriptor instead')
const GetUserCryptoFreezeResponse$json = {
  '1': 'GetUserCryptoFreezeResponse',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'is_frozen', '3': 2, '4': 1, '5': 8, '10': 'isFrozen'},
    {'1': 'frozen_by', '3': 3, '4': 1, '5': 9, '10': 'frozenBy'},
    {'1': 'reason', '3': 4, '4': 1, '5': 9, '10': 'reason'},
    {
      '1': 'frozen_at',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'frozenAt'
    },
  ],
};

/// Descriptor for `GetUserCryptoFreezeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserCryptoFreezeResponseDescriptor = $convert.base64Decode(
    'ChtHZXRVc2VyQ3J5cHRvRnJlZXplUmVzcG9uc2USFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEh'
    'sKCWlzX2Zyb3plbhgCIAEoCFIIaXNGcm96ZW4SGwoJZnJvemVuX2J5GAMgASgJUghmcm96ZW5C'
    'eRIWCgZyZWFzb24YBCABKAlSBnJlYXNvbhI3Cglmcm96ZW5fYXQYBSABKAsyGi5nb29nbGUucH'
    'JvdG9idWYuVGltZXN0YW1wUghmcm96ZW5BdA==');

@$core.Deprecated('Use cryptoPaginationInfoDescriptor instead')
const CryptoPaginationInfo$json = {
  '1': 'CryptoPaginationInfo',
  '2': [
    {'1': 'current_page', '3': 1, '4': 1, '5': 5, '10': 'currentPage'},
    {'1': 'total_pages', '3': 2, '4': 1, '5': 5, '10': 'totalPages'},
    {'1': 'total_items', '3': 3, '4': 1, '5': 5, '10': 'totalItems'},
    {'1': 'items_per_page', '3': 4, '4': 1, '5': 5, '10': 'itemsPerPage'},
    {'1': 'has_next', '3': 5, '4': 1, '5': 8, '10': 'hasNext'},
    {'1': 'has_prev', '3': 6, '4': 1, '5': 8, '10': 'hasPrev'},
  ],
};

/// Descriptor for `CryptoPaginationInfo`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cryptoPaginationInfoDescriptor = $convert.base64Decode(
    'ChRDcnlwdG9QYWdpbmF0aW9uSW5mbxIhCgxjdXJyZW50X3BhZ2UYASABKAVSC2N1cnJlbnRQYW'
    'dlEh8KC3RvdGFsX3BhZ2VzGAIgASgFUgp0b3RhbFBhZ2VzEh8KC3RvdGFsX2l0ZW1zGAMgASgF'
    'Ugp0b3RhbEl0ZW1zEiQKDml0ZW1zX3Blcl9wYWdlGAQgASgFUgxpdGVtc1BlclBhZ2USGQoIaG'
    'FzX25leHQYBSABKAhSB2hhc05leHQSGQoIaGFzX3ByZXYYBiABKAhSB2hhc1ByZXY=');

@$core.Deprecated('Use getSupportedAssetsRequestDescriptor instead')
const GetSupportedAssetsRequest$json = {
  '1': 'GetSupportedAssetsRequest',
  '2': [
    {'1': 'vs_currency', '3': 1, '4': 1, '5': 9, '10': 'vsCurrency'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `GetSupportedAssetsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSupportedAssetsRequestDescriptor =
    $convert.base64Decode(
        'ChlHZXRTdXBwb3J0ZWRBc3NldHNSZXF1ZXN0Eh8KC3ZzX2N1cnJlbmN5GAEgASgJUgp2c0N1cn'
        'JlbmN5EhIKBHBhZ2UYAiABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYAyABKAVSB3BlclBhZ2U=');

@$core.Deprecated('Use getSupportedAssetsResponseDescriptor instead')
const GetSupportedAssetsResponse$json = {
  '1': 'GetSupportedAssetsResponse',
  '2': [
    {
      '1': 'assets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoMessage',
      '10': 'assets'
    },
    {
      '1': 'pagination',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pb.CryptoPaginationInfo',
      '10': 'pagination'
    },
  ],
};

/// Descriptor for `GetSupportedAssetsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSupportedAssetsResponseDescriptor =
    $convert.base64Decode(
        'ChpHZXRTdXBwb3J0ZWRBc3NldHNSZXNwb25zZRIpCgZhc3NldHMYASADKAsyES5wYi5DcnlwdG'
        '9NZXNzYWdlUgZhc3NldHMSOAoKcGFnaW5hdGlvbhgCIAEoCzIYLnBiLkNyeXB0b1BhZ2luYXRp'
        'b25JbmZvUgpwYWdpbmF0aW9u');

@$core.Deprecated('Use getSpreadConfigRequestDescriptor instead')
const GetSpreadConfigRequest$json = {
  '1': 'GetSpreadConfigRequest',
  '2': [
    {'1': 'provider', '3': 1, '4': 1, '5': 9, '10': 'provider'},
    {'1': 'crypto_symbol', '3': 2, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'fiat_currency', '3': 3, '4': 1, '5': 9, '10': 'fiatCurrency'},
  ],
};

/// Descriptor for `GetSpreadConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSpreadConfigRequestDescriptor = $convert.base64Decode(
    'ChZHZXRTcHJlYWRDb25maWdSZXF1ZXN0EhoKCHByb3ZpZGVyGAEgASgJUghwcm92aWRlchIjCg'
    '1jcnlwdG9fc3ltYm9sGAIgASgJUgxjcnlwdG9TeW1ib2wSIwoNZmlhdF9jdXJyZW5jeRgDIAEo'
    'CVIMZmlhdEN1cnJlbmN5');

@$core.Deprecated('Use spreadConfigEntryDescriptor instead')
const SpreadConfigEntry$json = {
  '1': 'SpreadConfigEntry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'provider', '3': 2, '4': 1, '5': 9, '10': 'provider'},
    {'1': 'crypto_symbol', '3': 3, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'fiat_currency', '3': 4, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'buy_spread_bps', '3': 5, '4': 1, '5': 5, '10': 'buySpreadBps'},
    {'1': 'sell_spread_bps', '3': 6, '4': 1, '5': 5, '10': 'sellSpreadBps'},
    {'1': 'min_spread_amount', '3': 7, '4': 1, '5': 1, '10': 'minSpreadAmount'},
    {'1': 'max_spread_amount', '3': 8, '4': 1, '5': 1, '10': 'maxSpreadAmount'},
    {'1': 'is_active', '3': 9, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'notes', '3': 10, '4': 1, '5': 9, '10': 'notes'},
    {'1': 'created_by', '3': 11, '4': 1, '5': 9, '10': 'createdBy'},
    {'1': 'updated_by', '3': 12, '4': 1, '5': 9, '10': 'updatedBy'},
  ],
};

/// Descriptor for `SpreadConfigEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List spreadConfigEntryDescriptor = $convert.base64Decode(
    'ChFTcHJlYWRDb25maWdFbnRyeRIOCgJpZBgBIAEoCVICaWQSGgoIcHJvdmlkZXIYAiABKAlSCH'
    'Byb3ZpZGVyEiMKDWNyeXB0b19zeW1ib2wYAyABKAlSDGNyeXB0b1N5bWJvbBIjCg1maWF0X2N1'
    'cnJlbmN5GAQgASgJUgxmaWF0Q3VycmVuY3kSJAoOYnV5X3NwcmVhZF9icHMYBSABKAVSDGJ1eV'
    'NwcmVhZEJwcxImCg9zZWxsX3NwcmVhZF9icHMYBiABKAVSDXNlbGxTcHJlYWRCcHMSKgoRbWlu'
    'X3NwcmVhZF9hbW91bnQYByABKAFSD21pblNwcmVhZEFtb3VudBIqChFtYXhfc3ByZWFkX2Ftb3'
    'VudBgIIAEoAVIPbWF4U3ByZWFkQW1vdW50EhsKCWlzX2FjdGl2ZRgJIAEoCFIIaXNBY3RpdmUS'
    'FAoFbm90ZXMYCiABKAlSBW5vdGVzEh0KCmNyZWF0ZWRfYnkYCyABKAlSCWNyZWF0ZWRCeRIdCg'
    'p1cGRhdGVkX2J5GAwgASgJUgl1cGRhdGVkQnk=');

@$core.Deprecated('Use getSpreadConfigResponseDescriptor instead')
const GetSpreadConfigResponse$json = {
  '1': 'GetSpreadConfigResponse',
  '2': [
    {
      '1': 'configs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.SpreadConfigEntry',
      '10': 'configs'
    },
  ],
};

/// Descriptor for `GetSpreadConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSpreadConfigResponseDescriptor =
    $convert.base64Decode(
        'ChdHZXRTcHJlYWRDb25maWdSZXNwb25zZRIvCgdjb25maWdzGAEgAygLMhUucGIuU3ByZWFkQ2'
        '9uZmlnRW50cnlSB2NvbmZpZ3M=');

@$core.Deprecated('Use updateSpreadConfigRequestDescriptor instead')
const UpdateSpreadConfigRequest$json = {
  '1': 'UpdateSpreadConfigRequest',
  '2': [
    {'1': 'provider', '3': 1, '4': 1, '5': 9, '10': 'provider'},
    {'1': 'crypto_symbol', '3': 2, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'fiat_currency', '3': 3, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'buy_spread_bps', '3': 4, '4': 1, '5': 5, '10': 'buySpreadBps'},
    {'1': 'sell_spread_bps', '3': 5, '4': 1, '5': 5, '10': 'sellSpreadBps'},
    {'1': 'min_spread_amount', '3': 6, '4': 1, '5': 1, '10': 'minSpreadAmount'},
    {'1': 'max_spread_amount', '3': 7, '4': 1, '5': 1, '10': 'maxSpreadAmount'},
    {'1': 'is_active', '3': 8, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'notes', '3': 9, '4': 1, '5': 9, '10': 'notes'},
    {'1': 'updated_by', '3': 10, '4': 1, '5': 9, '10': 'updatedBy'},
  ],
};

/// Descriptor for `UpdateSpreadConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateSpreadConfigRequestDescriptor = $convert.base64Decode(
    'ChlVcGRhdGVTcHJlYWRDb25maWdSZXF1ZXN0EhoKCHByb3ZpZGVyGAEgASgJUghwcm92aWRlch'
    'IjCg1jcnlwdG9fc3ltYm9sGAIgASgJUgxjcnlwdG9TeW1ib2wSIwoNZmlhdF9jdXJyZW5jeRgD'
    'IAEoCVIMZmlhdEN1cnJlbmN5EiQKDmJ1eV9zcHJlYWRfYnBzGAQgASgFUgxidXlTcHJlYWRCcH'
    'MSJgoPc2VsbF9zcHJlYWRfYnBzGAUgASgFUg1zZWxsU3ByZWFkQnBzEioKEW1pbl9zcHJlYWRf'
    'YW1vdW50GAYgASgBUg9taW5TcHJlYWRBbW91bnQSKgoRbWF4X3NwcmVhZF9hbW91bnQYByABKA'
    'FSD21heFNwcmVhZEFtb3VudBIbCglpc19hY3RpdmUYCCABKAhSCGlzQWN0aXZlEhQKBW5vdGVz'
    'GAkgASgJUgVub3RlcxIdCgp1cGRhdGVkX2J5GAogASgJUgl1cGRhdGVkQnk=');

@$core.Deprecated('Use updateSpreadConfigResponseDescriptor instead')
const UpdateSpreadConfigResponse$json = {
  '1': 'UpdateSpreadConfigResponse',
  '2': [
    {
      '1': 'config',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.SpreadConfigEntry',
      '10': 'config'
    },
  ],
};

/// Descriptor for `UpdateSpreadConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateSpreadConfigResponseDescriptor =
    $convert.base64Decode(
        'ChpVcGRhdGVTcHJlYWRDb25maWdSZXNwb25zZRItCgZjb25maWcYASABKAsyFS5wYi5TcHJlYW'
        'RDb25maWdFbnRyeVIGY29uZmln');

@$core.Deprecated('Use getFeeConfigRequestDescriptor instead')
const GetFeeConfigRequest$json = {
  '1': 'GetFeeConfigRequest',
  '2': [
    {'1': 'provider', '3': 1, '4': 1, '5': 9, '10': 'provider'},
    {'1': 'crypto_symbol', '3': 2, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'fiat_currency', '3': 3, '4': 1, '5': 9, '10': 'fiatCurrency'},
  ],
};

/// Descriptor for `GetFeeConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFeeConfigRequestDescriptor = $convert.base64Decode(
    'ChNHZXRGZWVDb25maWdSZXF1ZXN0EhoKCHByb3ZpZGVyGAEgASgJUghwcm92aWRlchIjCg1jcn'
    'lwdG9fc3ltYm9sGAIgASgJUgxjcnlwdG9TeW1ib2wSIwoNZmlhdF9jdXJyZW5jeRgDIAEoCVIM'
    'ZmlhdEN1cnJlbmN5');

@$core.Deprecated('Use feeConfigEntryDescriptor instead')
const FeeConfigEntry$json = {
  '1': 'FeeConfigEntry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'provider', '3': 2, '4': 1, '5': 9, '10': 'provider'},
    {'1': 'crypto_symbol', '3': 3, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'fiat_currency', '3': 4, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'flat_fee', '3': 5, '4': 1, '5': 1, '10': 'flatFee'},
    {'1': 'percentage_bps', '3': 6, '4': 1, '5': 5, '10': 'percentageBps'},
    {'1': 'min_fee', '3': 7, '4': 1, '5': 1, '10': 'minFee'},
    {'1': 'max_fee', '3': 8, '4': 1, '5': 1, '10': 'maxFee'},
    {'1': 'is_active', '3': 9, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'notes', '3': 10, '4': 1, '5': 9, '10': 'notes'},
    {'1': 'created_by', '3': 11, '4': 1, '5': 9, '10': 'createdBy'},
    {'1': 'updated_by', '3': 12, '4': 1, '5': 9, '10': 'updatedBy'},
  ],
};

/// Descriptor for `FeeConfigEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List feeConfigEntryDescriptor = $convert.base64Decode(
    'Cg5GZWVDb25maWdFbnRyeRIOCgJpZBgBIAEoCVICaWQSGgoIcHJvdmlkZXIYAiABKAlSCHByb3'
    'ZpZGVyEiMKDWNyeXB0b19zeW1ib2wYAyABKAlSDGNyeXB0b1N5bWJvbBIjCg1maWF0X2N1cnJl'
    'bmN5GAQgASgJUgxmaWF0Q3VycmVuY3kSGQoIZmxhdF9mZWUYBSABKAFSB2ZsYXRGZWUSJQoOcG'
    'VyY2VudGFnZV9icHMYBiABKAVSDXBlcmNlbnRhZ2VCcHMSFwoHbWluX2ZlZRgHIAEoAVIGbWlu'
    'RmVlEhcKB21heF9mZWUYCCABKAFSBm1heEZlZRIbCglpc19hY3RpdmUYCSABKAhSCGlzQWN0aX'
    'ZlEhQKBW5vdGVzGAogASgJUgVub3RlcxIdCgpjcmVhdGVkX2J5GAsgASgJUgljcmVhdGVkQnkS'
    'HQoKdXBkYXRlZF9ieRgMIAEoCVIJdXBkYXRlZEJ5');

@$core.Deprecated('Use getFeeConfigResponseDescriptor instead')
const GetFeeConfigResponse$json = {
  '1': 'GetFeeConfigResponse',
  '2': [
    {
      '1': 'configs',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.FeeConfigEntry',
      '10': 'configs'
    },
  ],
};

/// Descriptor for `GetFeeConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFeeConfigResponseDescriptor = $convert.base64Decode(
    'ChRHZXRGZWVDb25maWdSZXNwb25zZRIsCgdjb25maWdzGAEgAygLMhIucGIuRmVlQ29uZmlnRW'
    '50cnlSB2NvbmZpZ3M=');

@$core.Deprecated('Use updateFeeConfigRequestDescriptor instead')
const UpdateFeeConfigRequest$json = {
  '1': 'UpdateFeeConfigRequest',
  '2': [
    {'1': 'provider', '3': 1, '4': 1, '5': 9, '10': 'provider'},
    {'1': 'crypto_symbol', '3': 2, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'fiat_currency', '3': 3, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'flat_fee', '3': 4, '4': 1, '5': 1, '10': 'flatFee'},
    {'1': 'percentage_bps', '3': 5, '4': 1, '5': 5, '10': 'percentageBps'},
    {'1': 'min_fee', '3': 6, '4': 1, '5': 1, '10': 'minFee'},
    {'1': 'max_fee', '3': 7, '4': 1, '5': 1, '10': 'maxFee'},
    {'1': 'is_active', '3': 8, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'notes', '3': 9, '4': 1, '5': 9, '10': 'notes'},
    {'1': 'updated_by', '3': 10, '4': 1, '5': 9, '10': 'updatedBy'},
  ],
};

/// Descriptor for `UpdateFeeConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateFeeConfigRequestDescriptor = $convert.base64Decode(
    'ChZVcGRhdGVGZWVDb25maWdSZXF1ZXN0EhoKCHByb3ZpZGVyGAEgASgJUghwcm92aWRlchIjCg'
    '1jcnlwdG9fc3ltYm9sGAIgASgJUgxjcnlwdG9TeW1ib2wSIwoNZmlhdF9jdXJyZW5jeRgDIAEo'
    'CVIMZmlhdEN1cnJlbmN5EhkKCGZsYXRfZmVlGAQgASgBUgdmbGF0RmVlEiUKDnBlcmNlbnRhZ2'
    'VfYnBzGAUgASgFUg1wZXJjZW50YWdlQnBzEhcKB21pbl9mZWUYBiABKAFSBm1pbkZlZRIXCgdt'
    'YXhfZmVlGAcgASgBUgZtYXhGZWUSGwoJaXNfYWN0aXZlGAggASgIUghpc0FjdGl2ZRIUCgVub3'
    'RlcxgJIAEoCVIFbm90ZXMSHQoKdXBkYXRlZF9ieRgKIAEoCVIJdXBkYXRlZEJ5');

@$core.Deprecated('Use updateFeeConfigResponseDescriptor instead')
const UpdateFeeConfigResponse$json = {
  '1': 'UpdateFeeConfigResponse',
  '2': [
    {
      '1': 'config',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.FeeConfigEntry',
      '10': 'config'
    },
  ],
};

/// Descriptor for `UpdateFeeConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateFeeConfigResponseDescriptor =
    $convert.base64Decode(
        'ChdVcGRhdGVGZWVDb25maWdSZXNwb25zZRIqCgZjb25maWcYASABKAsyEi5wYi5GZWVDb25maW'
        'dFbnRyeVIGY29uZmln');

@$core.Deprecated('Use getWalletReconciliationsRequestDescriptor instead')
const GetWalletReconciliationsRequest$json = {
  '1': 'GetWalletReconciliationsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'wallet_id', '3': 2, '4': 1, '5': 9, '10': 'walletId'},
    {
      '1': 'requires_attention',
      '3': 3,
      '4': 1,
      '5': 8,
      '10': 'requiresAttention'
    },
    {'1': 'limit', '3': 4, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'offset', '3': 5, '4': 1, '5': 5, '10': 'offset'},
  ],
};

/// Descriptor for `GetWalletReconciliationsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWalletReconciliationsRequestDescriptor =
    $convert.base64Decode(
        'Ch9HZXRXYWxsZXRSZWNvbmNpbGlhdGlvbnNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZX'
        'JJZBIbCgl3YWxsZXRfaWQYAiABKAlSCHdhbGxldElkEi0KEnJlcXVpcmVzX2F0dGVudGlvbhgD'
        'IAEoCFIRcmVxdWlyZXNBdHRlbnRpb24SFAoFbGltaXQYBCABKAVSBWxpbWl0EhYKBm9mZnNldB'
        'gFIAEoBVIGb2Zmc2V0');

@$core.Deprecated('Use walletReconciliationEntryDescriptor instead')
const WalletReconciliationEntry$json = {
  '1': 'WalletReconciliationEntry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'wallet_id', '3': 3, '4': 1, '5': 9, '10': 'walletId'},
    {'1': 'crypto_symbol', '3': 4, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'local_balance', '3': 5, '4': 1, '5': 1, '10': 'localBalance'},
    {'1': 'provider_balance', '3': 6, '4': 1, '5': 1, '10': 'providerBalance'},
    {'1': 'drift_amount', '3': 7, '4': 1, '5': 1, '10': 'driftAmount'},
    {'1': 'drift_percentage', '3': 8, '4': 1, '5': 1, '10': 'driftPercentage'},
    {'1': 'drift_direction', '3': 9, '4': 1, '5': 9, '10': 'driftDirection'},
    {'1': 'auto_corrected', '3': 10, '4': 1, '5': 8, '10': 'autoCorrected'},
    {
      '1': 'requires_attention',
      '3': 11,
      '4': 1,
      '5': 8,
      '10': 'requiresAttention'
    },
    {'1': 'triggered_by', '3': 12, '4': 1, '5': 9, '10': 'triggeredBy'},
    {'1': 'note', '3': 13, '4': 1, '5': 9, '10': 'note'},
    {
      '1': 'created_at',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
  ],
};

/// Descriptor for `WalletReconciliationEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List walletReconciliationEntryDescriptor = $convert.base64Decode(
    'ChlXYWxsZXRSZWNvbmNpbGlhdGlvbkVudHJ5Eg4KAmlkGAEgASgJUgJpZBIXCgd1c2VyX2lkGA'
    'IgASgJUgZ1c2VySWQSGwoJd2FsbGV0X2lkGAMgASgJUgh3YWxsZXRJZBIjCg1jcnlwdG9fc3lt'
    'Ym9sGAQgASgJUgxjcnlwdG9TeW1ib2wSIwoNbG9jYWxfYmFsYW5jZRgFIAEoAVIMbG9jYWxCYW'
    'xhbmNlEikKEHByb3ZpZGVyX2JhbGFuY2UYBiABKAFSD3Byb3ZpZGVyQmFsYW5jZRIhCgxkcmlm'
    'dF9hbW91bnQYByABKAFSC2RyaWZ0QW1vdW50EikKEGRyaWZ0X3BlcmNlbnRhZ2UYCCABKAFSD2'
    'RyaWZ0UGVyY2VudGFnZRInCg9kcmlmdF9kaXJlY3Rpb24YCSABKAlSDmRyaWZ0RGlyZWN0aW9u'
    'EiUKDmF1dG9fY29ycmVjdGVkGAogASgIUg1hdXRvQ29ycmVjdGVkEi0KEnJlcXVpcmVzX2F0dG'
    'VudGlvbhgLIAEoCFIRcmVxdWlyZXNBdHRlbnRpb24SIQoMdHJpZ2dlcmVkX2J5GAwgASgJUgt0'
    'cmlnZ2VyZWRCeRISCgRub3RlGA0gASgJUgRub3RlEjkKCmNyZWF0ZWRfYXQYDiABKAsyGi5nb2'
    '9nbGUucHJvdG9idWYuVGltZXN0YW1wUgljcmVhdGVkQXQ=');

@$core.Deprecated('Use getWalletReconciliationsResponseDescriptor instead')
const GetWalletReconciliationsResponse$json = {
  '1': 'GetWalletReconciliationsResponse',
  '2': [
    {
      '1': 'reconciliations',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.WalletReconciliationEntry',
      '10': 'reconciliations'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
  ],
};

/// Descriptor for `GetWalletReconciliationsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getWalletReconciliationsResponseDescriptor =
    $convert.base64Decode(
        'CiBHZXRXYWxsZXRSZWNvbmNpbGlhdGlvbnNSZXNwb25zZRJHCg9yZWNvbmNpbGlhdGlvbnMYAS'
        'ADKAsyHS5wYi5XYWxsZXRSZWNvbmNpbGlhdGlvbkVudHJ5Ug9yZWNvbmNpbGlhdGlvbnMSHwoL'
        'dG90YWxfY291bnQYAiABKAVSCnRvdGFsQ291bnQ=');

@$core.Deprecated('Use triggerWalletReconciliationRequestDescriptor instead')
const TriggerWalletReconciliationRequest$json = {
  '1': 'TriggerWalletReconciliationRequest',
  '2': [
    {'1': 'wallet_id', '3': 1, '4': 1, '5': 9, '10': 'walletId'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'all_users', '3': 3, '4': 1, '5': 8, '10': 'allUsers'},
    {'1': 'triggered_by', '3': 4, '4': 1, '5': 9, '10': 'triggeredBy'},
  ],
};

/// Descriptor for `TriggerWalletReconciliationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List triggerWalletReconciliationRequestDescriptor =
    $convert.base64Decode(
        'CiJUcmlnZ2VyV2FsbGV0UmVjb25jaWxpYXRpb25SZXF1ZXN0EhsKCXdhbGxldF9pZBgBIAEoCV'
        'IId2FsbGV0SWQSFwoHdXNlcl9pZBgCIAEoCVIGdXNlcklkEhsKCWFsbF91c2VycxgDIAEoCFII'
        'YWxsVXNlcnMSIQoMdHJpZ2dlcmVkX2J5GAQgASgJUgt0cmlnZ2VyZWRCeQ==');

@$core.Deprecated('Use triggerWalletReconciliationResponseDescriptor instead')
const TriggerWalletReconciliationResponse$json = {
  '1': 'TriggerWalletReconciliationResponse',
  '2': [
    {'1': 'wallets_checked', '3': 1, '4': 1, '5': 5, '10': 'walletsChecked'},
    {'1': 'drifts_found', '3': 2, '4': 1, '5': 5, '10': 'driftsFound'},
    {'1': 'auto_corrected', '3': 3, '4': 1, '5': 5, '10': 'autoCorrected'},
    {'1': 'flagged', '3': 4, '4': 1, '5': 5, '10': 'flagged'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {'1': 'message', '3': 6, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `TriggerWalletReconciliationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List triggerWalletReconciliationResponseDescriptor =
    $convert.base64Decode(
        'CiNUcmlnZ2VyV2FsbGV0UmVjb25jaWxpYXRpb25SZXNwb25zZRInCg93YWxsZXRzX2NoZWNrZW'
        'QYASABKAVSDndhbGxldHNDaGVja2VkEiEKDGRyaWZ0c19mb3VuZBgCIAEoBVILZHJpZnRzRm91'
        'bmQSJQoOYXV0b19jb3JyZWN0ZWQYAyABKAVSDWF1dG9Db3JyZWN0ZWQSGAoHZmxhZ2dlZBgEIA'
        'EoBVIHZmxhZ2dlZBIWCgZzdGF0dXMYBSABKAlSBnN0YXR1cxIYCgdtZXNzYWdlGAYgASgJUgdt'
        'ZXNzYWdl');

@$core.Deprecated('Use getSettlementsRequestDescriptor instead')
const GetSettlementsRequest$json = {
  '1': 'GetSettlementsRequest',
  '2': [
    {'1': 'fiat_currency', '3': 1, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `GetSettlementsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSettlementsRequestDescriptor = $convert.base64Decode(
    'ChVHZXRTZXR0bGVtZW50c1JlcXVlc3QSIwoNZmlhdF9jdXJyZW5jeRgBIAEoCVIMZmlhdEN1cn'
    'JlbmN5EhYKBnN0YXR1cxgCIAEoCVIGc3RhdHVzEhIKBHBhZ2UYAyABKAVSBHBhZ2USGQoIcGVy'
    'X3BhZ2UYBCABKAVSB3BlclBhZ2U=');

@$core.Deprecated('Use settlementEntryDescriptor instead')
const SettlementEntry$json = {
  '1': 'SettlementEntry',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'transaction_id', '3': 2, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'user_id', '3': 3, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'side', '3': 4, '4': 1, '5': 9, '10': 'side'},
    {'1': 'crypto_symbol', '3': 5, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'fiat_currency', '3': 6, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'user_fiat_amount', '3': 7, '4': 1, '5': 1, '10': 'userFiatAmount'},
    {
      '1': 'provider_fiat_amount',
      '3': 8,
      '4': 1,
      '5': 1,
      '10': 'providerFiatAmount'
    },
    {'1': 'spread_amount', '3': 9, '4': 1, '5': 1, '10': 'spreadAmount'},
    {'1': 'spread_bps', '3': 10, '4': 1, '5': 5, '10': 'spreadBps'},
    {'1': 'transaction_fee', '3': 11, '4': 1, '5': 1, '10': 'transactionFee'},
    {'1': 'provider_rate', '3': 12, '4': 1, '5': 1, '10': 'providerRate'},
    {'1': 'quoted_rate', '3': 13, '4': 1, '5': 1, '10': 'quotedRate'},
    {'1': 'crypto_amount', '3': 14, '4': 1, '5': 1, '10': 'cryptoAmount'},
    {
      '1': 'provider_order_id',
      '3': 15,
      '4': 1,
      '5': 9,
      '10': 'providerOrderId'
    },
    {'1': 'status', '3': 16, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'created_at',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
  ],
};

/// Descriptor for `SettlementEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List settlementEntryDescriptor = $convert.base64Decode(
    'Cg9TZXR0bGVtZW50RW50cnkSDgoCaWQYASABKAlSAmlkEiUKDnRyYW5zYWN0aW9uX2lkGAIgAS'
    'gJUg10cmFuc2FjdGlvbklkEhcKB3VzZXJfaWQYAyABKAlSBnVzZXJJZBISCgRzaWRlGAQgASgJ'
    'UgRzaWRlEiMKDWNyeXB0b19zeW1ib2wYBSABKAlSDGNyeXB0b1N5bWJvbBIjCg1maWF0X2N1cn'
    'JlbmN5GAYgASgJUgxmaWF0Q3VycmVuY3kSKAoQdXNlcl9maWF0X2Ftb3VudBgHIAEoAVIOdXNl'
    'ckZpYXRBbW91bnQSMAoUcHJvdmlkZXJfZmlhdF9hbW91bnQYCCABKAFSEnByb3ZpZGVyRmlhdE'
    'Ftb3VudBIjCg1zcHJlYWRfYW1vdW50GAkgASgBUgxzcHJlYWRBbW91bnQSHQoKc3ByZWFkX2Jw'
    'cxgKIAEoBVIJc3ByZWFkQnBzEicKD3RyYW5zYWN0aW9uX2ZlZRgLIAEoAVIOdHJhbnNhY3Rpb2'
    '5GZWUSIwoNcHJvdmlkZXJfcmF0ZRgMIAEoAVIMcHJvdmlkZXJSYXRlEh8KC3F1b3RlZF9yYXRl'
    'GA0gASgBUgpxdW90ZWRSYXRlEiMKDWNyeXB0b19hbW91bnQYDiABKAFSDGNyeXB0b0Ftb3VudB'
    'IqChFwcm92aWRlcl9vcmRlcl9pZBgPIAEoCVIPcHJvdmlkZXJPcmRlcklkEhYKBnN0YXR1cxgQ'
    'IAEoCVIGc3RhdHVzEjkKCmNyZWF0ZWRfYXQYESABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZX'
    'N0YW1wUgljcmVhdGVkQXQ=');

@$core.Deprecated('Use getSettlementsResponseDescriptor instead')
const GetSettlementsResponse$json = {
  '1': 'GetSettlementsResponse',
  '2': [
    {
      '1': 'settlements',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.SettlementEntry',
      '10': 'settlements'
    },
    {'1': 'total_count', '3': 2, '4': 1, '5': 5, '10': 'totalCount'},
    {'1': 'total_spread', '3': 3, '4': 1, '5': 1, '10': 'totalSpread'},
  ],
};

/// Descriptor for `GetSettlementsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSettlementsResponseDescriptor = $convert.base64Decode(
    'ChZHZXRTZXR0bGVtZW50c1Jlc3BvbnNlEjUKC3NldHRsZW1lbnRzGAEgAygLMhMucGIuU2V0dG'
    'xlbWVudEVudHJ5UgtzZXR0bGVtZW50cxIfCgt0b3RhbF9jb3VudBgCIAEoBVIKdG90YWxDb3Vu'
    'dBIhCgx0b3RhbF9zcHJlYWQYAyABKAFSC3RvdGFsU3ByZWFk');

@$core.Deprecated('Use markSettlementsPaidRequestDescriptor instead')
const MarkSettlementsPaidRequest$json = {
  '1': 'MarkSettlementsPaidRequest',
  '2': [
    {'1': 'settlement_ids', '3': 1, '4': 3, '5': 9, '10': 'settlementIds'},
    {'1': 'paid_by', '3': 2, '4': 1, '5': 9, '10': 'paidBy'},
  ],
};

/// Descriptor for `MarkSettlementsPaidRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markSettlementsPaidRequestDescriptor =
    $convert.base64Decode(
        'ChpNYXJrU2V0dGxlbWVudHNQYWlkUmVxdWVzdBIlCg5zZXR0bGVtZW50X2lkcxgBIAMoCVINc2'
        'V0dGxlbWVudElkcxIXCgdwYWlkX2J5GAIgASgJUgZwYWlkQnk=');

@$core.Deprecated('Use adminGetMasterFloatRequestDescriptor instead')
const AdminGetMasterFloatRequest$json = {
  '1': 'AdminGetMasterFloatRequest',
};

/// Descriptor for `AdminGetMasterFloatRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetMasterFloatRequestDescriptor =
    $convert.base64Decode('ChpBZG1pbkdldE1hc3RlckZsb2F0UmVxdWVzdA==');

@$core.Deprecated('Use adminMasterFloatBalanceDescriptor instead')
const AdminMasterFloatBalance$json = {
  '1': 'AdminMasterFloatBalance',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {
      '1': 'local_balance_minor_units',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'localBalanceMinorUnits'
    },
    {
      '1': 'quidax_balance_minor_units',
      '3': 3,
      '4': 1,
      '5': 3,
      '10': 'quidaxBalanceMinorUnits'
    },
    {'1': 'drift_minor_units', '3': 4, '4': 1, '5': 3, '10': 'driftMinorUnits'},
    {
      '1': 'drift_tolerance_minor_units',
      '3': 5,
      '4': 1,
      '5': 3,
      '10': 'driftToleranceMinorUnits'
    },
    {'1': 'last_synced_at', '3': 6, '4': 1, '5': 9, '10': 'lastSyncedAt'},
    {
      '1': 'last_drift_alert_at',
      '3': 7,
      '4': 1,
      '5': 9,
      '10': 'lastDriftAlertAt'
    },
  ],
};

/// Descriptor for `AdminMasterFloatBalance`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminMasterFloatBalanceDescriptor = $convert.base64Decode(
    'ChdBZG1pbk1hc3RlckZsb2F0QmFsYW5jZRIaCghjdXJyZW5jeRgBIAEoCVIIY3VycmVuY3kSOQ'
    'oZbG9jYWxfYmFsYW5jZV9taW5vcl91bml0cxgCIAEoA1IWbG9jYWxCYWxhbmNlTWlub3JVbml0'
    'cxI7ChpxdWlkYXhfYmFsYW5jZV9taW5vcl91bml0cxgDIAEoA1IXcXVpZGF4QmFsYW5jZU1pbm'
    '9yVW5pdHMSKgoRZHJpZnRfbWlub3JfdW5pdHMYBCABKANSD2RyaWZ0TWlub3JVbml0cxI9Chtk'
    'cmlmdF90b2xlcmFuY2VfbWlub3JfdW5pdHMYBSABKANSGGRyaWZ0VG9sZXJhbmNlTWlub3JVbm'
    'l0cxIkCg5sYXN0X3N5bmNlZF9hdBgGIAEoCVIMbGFzdFN5bmNlZEF0Ei0KE2xhc3RfZHJpZnRf'
    'YWxlcnRfYXQYByABKAlSEGxhc3REcmlmdEFsZXJ0QXQ=');

@$core.Deprecated('Use adminMasterFloatTransferDescriptor instead')
const AdminMasterFloatTransfer$json = {
  '1': 'AdminMasterFloatTransfer',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reference', '3': 2, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'direction', '3': 3, '4': 1, '5': 9, '10': 'direction'},
    {'1': 'currency', '3': 4, '4': 1, '5': 9, '10': 'currency'},
    {
      '1': 'amount_minor_units',
      '3': 5,
      '4': 1,
      '5': 3,
      '10': 'amountMinorUnits'
    },
    {'1': 'status', '3': 6, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'quidax_withdraw_id',
      '3': 7,
      '4': 1,
      '5': 9,
      '10': 'quidaxWithdrawId'
    },
    {'1': 'created_at', '3': 8, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'done_at', '3': 9, '4': 1, '5': 9, '10': 'doneAt'},
  ],
};

/// Descriptor for `AdminMasterFloatTransfer`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminMasterFloatTransferDescriptor = $convert.base64Decode(
    'ChhBZG1pbk1hc3RlckZsb2F0VHJhbnNmZXISDgoCaWQYASABKAlSAmlkEhwKCXJlZmVyZW5jZR'
    'gCIAEoCVIJcmVmZXJlbmNlEhwKCWRpcmVjdGlvbhgDIAEoCVIJZGlyZWN0aW9uEhoKCGN1cnJl'
    'bmN5GAQgASgJUghjdXJyZW5jeRIsChJhbW91bnRfbWlub3JfdW5pdHMYBSABKANSEGFtb3VudE'
    '1pbm9yVW5pdHMSFgoGc3RhdHVzGAYgASgJUgZzdGF0dXMSLAoScXVpZGF4X3dpdGhkcmF3X2lk'
    'GAcgASgJUhBxdWlkYXhXaXRoZHJhd0lkEh0KCmNyZWF0ZWRfYXQYCCABKAlSCWNyZWF0ZWRBdB'
    'IXCgdkb25lX2F0GAkgASgJUgZkb25lQXQ=');

@$core.Deprecated('Use adminGetMasterFloatResponseDescriptor instead')
const AdminGetMasterFloatResponse$json = {
  '1': 'AdminGetMasterFloatResponse',
  '2': [
    {
      '1': 'balances',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminMasterFloatBalance',
      '10': 'balances'
    },
    {
      '1': 'pending_transfers',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminMasterFloatTransfer',
      '10': 'pendingTransfers'
    },
    {'1': 'data_source', '3': 3, '4': 1, '5': 9, '10': 'dataSource'},
  ],
};

/// Descriptor for `AdminGetMasterFloatResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetMasterFloatResponseDescriptor = $convert.base64Decode(
    'ChtBZG1pbkdldE1hc3RlckZsb2F0UmVzcG9uc2USNwoIYmFsYW5jZXMYASADKAsyGy5wYi5BZG'
    '1pbk1hc3RlckZsb2F0QmFsYW5jZVIIYmFsYW5jZXMSSQoRcGVuZGluZ190cmFuc2ZlcnMYAiAD'
    'KAsyHC5wYi5BZG1pbk1hc3RlckZsb2F0VHJhbnNmZXJSEHBlbmRpbmdUcmFuc2ZlcnMSHwoLZG'
    'F0YV9zb3VyY2UYAyABKAlSCmRhdGFTb3VyY2U=');

@$core.Deprecated('Use adminTriggerMasterFloatReconRequestDescriptor instead')
const AdminTriggerMasterFloatReconRequest$json = {
  '1': 'AdminTriggerMasterFloatReconRequest',
};

/// Descriptor for `AdminTriggerMasterFloatReconRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminTriggerMasterFloatReconRequestDescriptor =
    $convert
        .base64Decode('CiNBZG1pblRyaWdnZXJNYXN0ZXJGbG9hdFJlY29uUmVxdWVzdA==');

@$core.Deprecated('Use adminTriggerMasterFloatReconResponseDescriptor instead')
const AdminTriggerMasterFloatReconResponse$json = {
  '1': 'AdminTriggerMasterFloatReconResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `AdminTriggerMasterFloatReconResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminTriggerMasterFloatReconResponseDescriptor =
    $convert.base64Decode(
        'CiRBZG1pblRyaWdnZXJNYXN0ZXJGbG9hdFJlY29uUmVzcG9uc2USFgoGc3RhdHVzGAEgASgJUg'
        'ZzdGF0dXM=');

@$core.Deprecated('Use adminPushMasterFloatRequestDescriptor instead')
const AdminPushMasterFloatRequest$json = {
  '1': 'AdminPushMasterFloatRequest',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {
      '1': 'amount_minor_units',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'amountMinorUnits'
    },
    {'1': 'target_quidax_uid', '3': 3, '4': 1, '5': 9, '10': 'targetQuidaxUid'},
    {'1': 'reference', '3': 4, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'narration', '3': 5, '4': 1, '5': 9, '10': 'narration'},
  ],
};

/// Descriptor for `AdminPushMasterFloatRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminPushMasterFloatRequestDescriptor = $convert.base64Decode(
    'ChtBZG1pblB1c2hNYXN0ZXJGbG9hdFJlcXVlc3QSGgoIY3VycmVuY3kYASABKAlSCGN1cnJlbm'
    'N5EiwKEmFtb3VudF9taW5vcl91bml0cxgCIAEoA1IQYW1vdW50TWlub3JVbml0cxIqChF0YXJn'
    'ZXRfcXVpZGF4X3VpZBgDIAEoCVIPdGFyZ2V0UXVpZGF4VWlkEhwKCXJlZmVyZW5jZRgEIAEoCV'
    'IJcmVmZXJlbmNlEhwKCW5hcnJhdGlvbhgFIAEoCVIJbmFycmF0aW9u');

@$core.Deprecated('Use adminPushMasterFloatResponseDescriptor instead')
const AdminPushMasterFloatResponse$json = {
  '1': 'AdminPushMasterFloatResponse',
  '2': [
    {'1': 'transfer_id', '3': 1, '4': 1, '5': 9, '10': 'transferId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `AdminPushMasterFloatResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminPushMasterFloatResponseDescriptor =
    $convert.base64Decode(
        'ChxBZG1pblB1c2hNYXN0ZXJGbG9hdFJlc3BvbnNlEh8KC3RyYW5zZmVyX2lkGAEgASgJUgp0cm'
        'Fuc2ZlcklkEhYKBnN0YXR1cxgCIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use adminListSwapTransactionsRequestDescriptor instead')
const AdminListSwapTransactionsRequest$json = {
  '1': 'AdminListSwapTransactionsRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListSwapTransactionsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListSwapTransactionsRequestDescriptor =
    $convert.base64Decode(
        'CiBBZG1pbkxpc3RTd2FwVHJhbnNhY3Rpb25zUmVxdWVzdBIWCgZzdGF0dXMYASABKAlSBnN0YX'
        'R1cxISCgRwYWdlGAIgASgFUgRwYWdlEhkKCHBlcl9wYWdlGAMgASgFUgdwZXJQYWdl');

@$core.Deprecated('Use adminSwapTransactionListItemDescriptor instead')
const AdminSwapTransactionListItem$json = {
  '1': 'AdminSwapTransactionListItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reference', '3': 2, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'user_id', '3': 3, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'side', '3': 4, '4': 1, '5': 9, '10': 'side'},
    {'1': 'from_currency', '3': 5, '4': 1, '5': 9, '10': 'fromCurrency'},
    {'1': 'to_currency', '3': 6, '4': 1, '5': 9, '10': 'toCurrency'},
    {'1': 'from_amount', '3': 7, '4': 1, '5': 9, '10': 'fromAmount'},
    {'1': 'to_amount', '3': 8, '4': 1, '5': 9, '10': 'toAmount'},
    {'1': 'status', '3': 9, '4': 1, '5': 9, '10': 'status'},
    {'1': 'spread_bps', '3': 10, '4': 1, '5': 5, '10': 'spreadBps'},
    {'1': 'quidax_swap_id', '3': 11, '4': 1, '5': 9, '10': 'quidaxSwapId'},
    {'1': 'created_at', '3': 12, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'completed_at', '3': 13, '4': 1, '5': 9, '10': 'completedAt'},
    {
      '1': 'spread_minor_units',
      '3': 14,
      '4': 1,
      '5': 3,
      '10': 'spreadMinorUnits'
    },
    {'1': 'error_class', '3': 15, '4': 1, '5': 9, '10': 'errorClass'},
    {'1': 'delivery_status', '3': 16, '4': 1, '5': 9, '10': 'deliveryStatus'},
    {
      '1': 'settlement_status',
      '3': 17,
      '4': 1,
      '5': 9,
      '10': 'settlementStatus'
    },
  ],
};

/// Descriptor for `AdminSwapTransactionListItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminSwapTransactionListItemDescriptor = $convert.base64Decode(
    'ChxBZG1pblN3YXBUcmFuc2FjdGlvbkxpc3RJdGVtEg4KAmlkGAEgASgJUgJpZBIcCglyZWZlcm'
    'VuY2UYAiABKAlSCXJlZmVyZW5jZRIXCgd1c2VyX2lkGAMgASgJUgZ1c2VySWQSEgoEc2lkZRgE'
    'IAEoCVIEc2lkZRIjCg1mcm9tX2N1cnJlbmN5GAUgASgJUgxmcm9tQ3VycmVuY3kSHwoLdG9fY3'
    'VycmVuY3kYBiABKAlSCnRvQ3VycmVuY3kSHwoLZnJvbV9hbW91bnQYByABKAlSCmZyb21BbW91'
    'bnQSGwoJdG9fYW1vdW50GAggASgJUgh0b0Ftb3VudBIWCgZzdGF0dXMYCSABKAlSBnN0YXR1cx'
    'IdCgpzcHJlYWRfYnBzGAogASgFUglzcHJlYWRCcHMSJAoOcXVpZGF4X3N3YXBfaWQYCyABKAlS'
    'DHF1aWRheFN3YXBJZBIdCgpjcmVhdGVkX2F0GAwgASgJUgljcmVhdGVkQXQSIQoMY29tcGxldG'
    'VkX2F0GA0gASgJUgtjb21wbGV0ZWRBdBIsChJzcHJlYWRfbWlub3JfdW5pdHMYDiABKANSEHNw'
    'cmVhZE1pbm9yVW5pdHMSHwoLZXJyb3JfY2xhc3MYDyABKAlSCmVycm9yQ2xhc3MSJwoPZGVsaX'
    'Zlcnlfc3RhdHVzGBAgASgJUg5kZWxpdmVyeVN0YXR1cxIrChFzZXR0bGVtZW50X3N0YXR1cxgR'
    'IAEoCVIQc2V0dGxlbWVudFN0YXR1cw==');

@$core.Deprecated('Use adminListSwapTransactionsResponseDescriptor instead')
const AdminListSwapTransactionsResponse$json = {
  '1': 'AdminListSwapTransactionsResponse',
  '2': [
    {
      '1': 'transactions',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminSwapTransactionListItem',
      '10': 'transactions'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
  ],
};

/// Descriptor for `AdminListSwapTransactionsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListSwapTransactionsResponseDescriptor =
    $convert.base64Decode(
        'CiFBZG1pbkxpc3RTd2FwVHJhbnNhY3Rpb25zUmVzcG9uc2USRAoMdHJhbnNhY3Rpb25zGAEgAy'
        'gLMiAucGIuQWRtaW5Td2FwVHJhbnNhY3Rpb25MaXN0SXRlbVIMdHJhbnNhY3Rpb25zEhQKBXRv'
        'dGFsGAIgASgFUgV0b3RhbA==');

@$core.Deprecated('Use adminGetCryptoRevenueSummaryRequestDescriptor instead')
const AdminGetCryptoRevenueSummaryRequest$json = {
  '1': 'AdminGetCryptoRevenueSummaryRequest',
  '2': [
    {'1': 'from_date', '3': 1, '4': 1, '5': 9, '10': 'fromDate'},
    {'1': 'to_date', '3': 2, '4': 1, '5': 9, '10': 'toDate'},
  ],
};

/// Descriptor for `AdminGetCryptoRevenueSummaryRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetCryptoRevenueSummaryRequestDescriptor =
    $convert.base64Decode(
        'CiNBZG1pbkdldENyeXB0b1JldmVudWVTdW1tYXJ5UmVxdWVzdBIbCglmcm9tX2RhdGUYASABKA'
        'lSCGZyb21EYXRlEhcKB3RvX2RhdGUYAiABKAlSBnRvRGF0ZQ==');

@$core.Deprecated('Use cryptoRevenueByCurrencyDescriptor instead')
const CryptoRevenueByCurrency$json = {
  '1': 'CryptoRevenueByCurrency',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'swap_spread_minor', '3': 2, '4': 1, '5': 3, '10': 'swapSpreadMinor'},
    {'1': 'send_fee_minor', '3': 3, '4': 1, '5': 3, '10': 'sendFeeMinor'},
    {'1': 'total_minor', '3': 4, '4': 1, '5': 3, '10': 'totalMinor'},
    {'1': 'swap_count', '3': 5, '4': 1, '5': 3, '10': 'swapCount'},
    {'1': 'send_count', '3': 6, '4': 1, '5': 3, '10': 'sendCount'},
  ],
};

/// Descriptor for `CryptoRevenueByCurrency`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cryptoRevenueByCurrencyDescriptor = $convert.base64Decode(
    'ChdDcnlwdG9SZXZlbnVlQnlDdXJyZW5jeRIaCghjdXJyZW5jeRgBIAEoCVIIY3VycmVuY3kSKg'
    'oRc3dhcF9zcHJlYWRfbWlub3IYAiABKANSD3N3YXBTcHJlYWRNaW5vchIkCg5zZW5kX2ZlZV9t'
    'aW5vchgDIAEoA1IMc2VuZEZlZU1pbm9yEh8KC3RvdGFsX21pbm9yGAQgASgDUgp0b3RhbE1pbm'
    '9yEh0KCnN3YXBfY291bnQYBSABKANSCXN3YXBDb3VudBIdCgpzZW5kX2NvdW50GAYgASgDUglz'
    'ZW5kQ291bnQ=');

@$core.Deprecated('Use cryptoRevenueByOpDescriptor instead')
const CryptoRevenueByOp$json = {
  '1': 'CryptoRevenueByOp',
  '2': [
    {'1': 'op_type', '3': 1, '4': 1, '5': 9, '10': 'opType'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'total_minor', '3': 3, '4': 1, '5': 3, '10': 'totalMinor'},
    {'1': 'txn_count', '3': 4, '4': 1, '5': 3, '10': 'txnCount'},
  ],
};

/// Descriptor for `CryptoRevenueByOp`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cryptoRevenueByOpDescriptor = $convert.base64Decode(
    'ChFDcnlwdG9SZXZlbnVlQnlPcBIXCgdvcF90eXBlGAEgASgJUgZvcFR5cGUSGgoIY3VycmVuY3'
    'kYAiABKAlSCGN1cnJlbmN5Eh8KC3RvdGFsX21pbm9yGAMgASgDUgp0b3RhbE1pbm9yEhsKCXR4'
    'bl9jb3VudBgEIAEoA1IIdHhuQ291bnQ=');

@$core.Deprecated('Use adminGetCryptoRevenueSummaryResponseDescriptor instead')
const AdminGetCryptoRevenueSummaryResponse$json = {
  '1': 'AdminGetCryptoRevenueSummaryResponse',
  '2': [
    {
      '1': 'by_currency',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoRevenueByCurrency',
      '10': 'byCurrency'
    },
    {'1': 'swap_count_total', '3': 2, '4': 1, '5': 3, '10': 'swapCountTotal'},
    {'1': 'send_count_total', '3': 3, '4': 1, '5': 3, '10': 'sendCountTotal'},
    {
      '1': 'by_op',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoRevenueByOp',
      '10': 'byOp'
    },
    {
      '1': 'grand_total_by_currency',
      '3': 5,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoRevenueByCurrency',
      '10': 'grandTotalByCurrency'
    },
    {'1': 'txn_count_total', '3': 6, '4': 1, '5': 3, '10': 'txnCountTotal'},
  ],
};

/// Descriptor for `AdminGetCryptoRevenueSummaryResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetCryptoRevenueSummaryResponseDescriptor = $convert.base64Decode(
    'CiRBZG1pbkdldENyeXB0b1JldmVudWVTdW1tYXJ5UmVzcG9uc2USPAoLYnlfY3VycmVuY3kYAS'
    'ADKAsyGy5wYi5DcnlwdG9SZXZlbnVlQnlDdXJyZW5jeVIKYnlDdXJyZW5jeRIoChBzd2FwX2Nv'
    'dW50X3RvdGFsGAIgASgDUg5zd2FwQ291bnRUb3RhbBIoChBzZW5kX2NvdW50X3RvdGFsGAMgAS'
    'gDUg5zZW5kQ291bnRUb3RhbBIqCgVieV9vcBgEIAMoCzIVLnBiLkNyeXB0b1JldmVudWVCeU9w'
    'UgRieU9wElIKF2dyYW5kX3RvdGFsX2J5X2N1cnJlbmN5GAUgAygLMhsucGIuQ3J5cHRvUmV2ZW'
    '51ZUJ5Q3VycmVuY3lSFGdyYW5kVG90YWxCeUN1cnJlbmN5EiYKD3R4bl9jb3VudF90b3RhbBgG'
    'IAEoA1INdHhuQ291bnRUb3RhbA==');

@$core.Deprecated('Use adminListStuckSwapsRequestDescriptor instead')
const AdminListStuckSwapsRequest$json = {
  '1': 'AdminListStuckSwapsRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 2, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListStuckSwapsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListStuckSwapsRequestDescriptor =
    $convert.base64Decode(
        'ChpBZG1pbkxpc3RTdHVja1N3YXBzUmVxdWVzdBISCgRwYWdlGAEgASgFUgRwYWdlEhkKCHBlcl'
        '9wYWdlGAIgASgFUgdwZXJQYWdl');

@$core.Deprecated('Use adminStuckSwapItemDescriptor instead')
const AdminStuckSwapItem$json = {
  '1': 'AdminStuckSwapItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reference', '3': 2, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'user_id', '3': 3, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'side', '3': 4, '4': 1, '5': 9, '10': 'side'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {'1': 'from_currency', '3': 6, '4': 1, '5': 9, '10': 'fromCurrency'},
    {'1': 'to_currency', '3': 7, '4': 1, '5': 9, '10': 'toCurrency'},
    {'1': 'from_amount', '3': 8, '4': 1, '5': 9, '10': 'fromAmount'},
    {'1': 'created_at', '3': 9, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 10, '4': 1, '5': 9, '10': 'updatedAt'},
    {'1': 'age_seconds', '3': 11, '4': 1, '5': 3, '10': 'ageSeconds'},
    {'1': 'recon_attempts', '3': 12, '4': 1, '5': 5, '10': 'reconAttempts'},
    {'1': 'last_error', '3': 13, '4': 1, '5': 9, '10': 'lastError'},
    {'1': 'quidax_swap_id', '3': 14, '4': 1, '5': 9, '10': 'quidaxSwapId'},
  ],
};

/// Descriptor for `AdminStuckSwapItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminStuckSwapItemDescriptor = $convert.base64Decode(
    'ChJBZG1pblN0dWNrU3dhcEl0ZW0SDgoCaWQYASABKAlSAmlkEhwKCXJlZmVyZW5jZRgCIAEoCV'
    'IJcmVmZXJlbmNlEhcKB3VzZXJfaWQYAyABKAlSBnVzZXJJZBISCgRzaWRlGAQgASgJUgRzaWRl'
    'EhYKBnN0YXR1cxgFIAEoCVIGc3RhdHVzEiMKDWZyb21fY3VycmVuY3kYBiABKAlSDGZyb21DdX'
    'JyZW5jeRIfCgt0b19jdXJyZW5jeRgHIAEoCVIKdG9DdXJyZW5jeRIfCgtmcm9tX2Ftb3VudBgI'
    'IAEoCVIKZnJvbUFtb3VudBIdCgpjcmVhdGVkX2F0GAkgASgJUgljcmVhdGVkQXQSHQoKdXBkYX'
    'RlZF9hdBgKIAEoCVIJdXBkYXRlZEF0Eh8KC2FnZV9zZWNvbmRzGAsgASgDUgphZ2VTZWNvbmRz'
    'EiUKDnJlY29uX2F0dGVtcHRzGAwgASgFUg1yZWNvbkF0dGVtcHRzEh0KCmxhc3RfZXJyb3IYDS'
    'ABKAlSCWxhc3RFcnJvchIkCg5xdWlkYXhfc3dhcF9pZBgOIAEoCVIMcXVpZGF4U3dhcElk');

@$core.Deprecated('Use adminListStuckSwapsResponseDescriptor instead')
const AdminListStuckSwapsResponse$json = {
  '1': 'AdminListStuckSwapsResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminStuckSwapItem',
      '10': 'items'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {
      '1': 'stale_after_seconds',
      '3': 3,
      '4': 1,
      '5': 3,
      '10': 'staleAfterSeconds'
    },
  ],
};

/// Descriptor for `AdminListStuckSwapsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListStuckSwapsResponseDescriptor =
    $convert.base64Decode(
        'ChtBZG1pbkxpc3RTdHVja1N3YXBzUmVzcG9uc2USLAoFaXRlbXMYASADKAsyFi5wYi5BZG1pbl'
        'N0dWNrU3dhcEl0ZW1SBWl0ZW1zEhQKBXRvdGFsGAIgASgFUgV0b3RhbBIuChNzdGFsZV9hZnRl'
        'cl9zZWNvbmRzGAMgASgDUhFzdGFsZUFmdGVyU2Vjb25kcw==');

@$core
    .Deprecated('Use adminGetCryptoRevenueTimeseriesRequestDescriptor instead')
const AdminGetCryptoRevenueTimeseriesRequest$json = {
  '1': 'AdminGetCryptoRevenueTimeseriesRequest',
  '2': [
    {'1': 'from_date', '3': 1, '4': 1, '5': 9, '10': 'fromDate'},
    {'1': 'to_date', '3': 2, '4': 1, '5': 9, '10': 'toDate'},
    {'1': 'currency', '3': 3, '4': 1, '5': 9, '10': 'currency'},
  ],
};

/// Descriptor for `AdminGetCryptoRevenueTimeseriesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetCryptoRevenueTimeseriesRequestDescriptor =
    $convert.base64Decode(
        'CiZBZG1pbkdldENyeXB0b1JldmVudWVUaW1lc2VyaWVzUmVxdWVzdBIbCglmcm9tX2RhdGUYAS'
        'ABKAlSCGZyb21EYXRlEhcKB3RvX2RhdGUYAiABKAlSBnRvRGF0ZRIaCghjdXJyZW5jeRgDIAEo'
        'CVIIY3VycmVuY3k=');

@$core.Deprecated('Use cryptoRevenueDayPointDescriptor instead')
const CryptoRevenueDayPoint$json = {
  '1': 'CryptoRevenueDayPoint',
  '2': [
    {'1': 'day', '3': 1, '4': 1, '5': 9, '10': 'day'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'net_minor', '3': 3, '4': 1, '5': 3, '10': 'netMinor'},
    {'1': 'txn_count', '3': 4, '4': 1, '5': 3, '10': 'txnCount'},
  ],
};

/// Descriptor for `CryptoRevenueDayPoint`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cryptoRevenueDayPointDescriptor = $convert.base64Decode(
    'ChVDcnlwdG9SZXZlbnVlRGF5UG9pbnQSEAoDZGF5GAEgASgJUgNkYXkSGgoIY3VycmVuY3kYAi'
    'ABKAlSCGN1cnJlbmN5EhsKCW5ldF9taW5vchgDIAEoA1IIbmV0TWlub3ISGwoJdHhuX2NvdW50'
    'GAQgASgDUgh0eG5Db3VudA==');

@$core
    .Deprecated('Use adminGetCryptoRevenueTimeseriesResponseDescriptor instead')
const AdminGetCryptoRevenueTimeseriesResponse$json = {
  '1': 'AdminGetCryptoRevenueTimeseriesResponse',
  '2': [
    {
      '1': 'points',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.CryptoRevenueDayPoint',
      '10': 'points'
    },
    {'1': 'net_total_minor', '3': 2, '4': 1, '5': 3, '10': 'netTotalMinor'},
  ],
};

/// Descriptor for `AdminGetCryptoRevenueTimeseriesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetCryptoRevenueTimeseriesResponseDescriptor =
    $convert.base64Decode(
        'CidBZG1pbkdldENyeXB0b1JldmVudWVUaW1lc2VyaWVzUmVzcG9uc2USMQoGcG9pbnRzGAEgAy'
        'gLMhkucGIuQ3J5cHRvUmV2ZW51ZURheVBvaW50UgZwb2ludHMSJgoPbmV0X3RvdGFsX21pbm9y'
        'GAIgASgDUg1uZXRUb3RhbE1pbm9y');

@$core.Deprecated('Use adminListTriageQueueRequestDescriptor instead')
const AdminListTriageQueueRequest$json = {
  '1': 'AdminListTriageQueueRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 2, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListTriageQueueRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListTriageQueueRequestDescriptor =
    $convert.base64Decode(
        'ChtBZG1pbkxpc3RUcmlhZ2VRdWV1ZVJlcXVlc3QSEgoEcGFnZRgBIAEoBVIEcGFnZRIZCghwZX'
        'JfcGFnZRgCIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use adminTriageItemDescriptor instead')
const AdminTriageItem$json = {
  '1': 'AdminTriageItem',
  '2': [
    {'1': 'source', '3': 1, '4': 1, '5': 9, '10': 'source'},
    {'1': 'id', '3': 2, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reference', '3': 3, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'user_id', '3': 4, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'kind', '3': 5, '4': 1, '5': 9, '10': 'kind'},
    {'1': 'status', '3': 6, '4': 1, '5': 9, '10': 'status'},
    {'1': 'currency', '3': 7, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'amount', '3': 8, '4': 1, '5': 9, '10': 'amount'},
    {'1': 'last_error', '3': 9, '4': 1, '5': 9, '10': 'lastError'},
    {'1': 'created_at', '3': 10, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 11, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `AdminTriageItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminTriageItemDescriptor = $convert.base64Decode(
    'Cg9BZG1pblRyaWFnZUl0ZW0SFgoGc291cmNlGAEgASgJUgZzb3VyY2USDgoCaWQYAiABKAlSAm'
    'lkEhwKCXJlZmVyZW5jZRgDIAEoCVIJcmVmZXJlbmNlEhcKB3VzZXJfaWQYBCABKAlSBnVzZXJJ'
    'ZBISCgRraW5kGAUgASgJUgRraW5kEhYKBnN0YXR1cxgGIAEoCVIGc3RhdHVzEhoKCGN1cnJlbm'
    'N5GAcgASgJUghjdXJyZW5jeRIWCgZhbW91bnQYCCABKAlSBmFtb3VudBIdCgpsYXN0X2Vycm9y'
    'GAkgASgJUglsYXN0RXJyb3ISHQoKY3JlYXRlZF9hdBgKIAEoCVIJY3JlYXRlZEF0Eh0KCnVwZG'
    'F0ZWRfYXQYCyABKAlSCXVwZGF0ZWRBdA==');

@$core.Deprecated('Use adminListTriageQueueResponseDescriptor instead')
const AdminListTriageQueueResponse$json = {
  '1': 'AdminListTriageQueueResponse',
  '2': [
    {
      '1': 'items',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminTriageItem',
      '10': 'items'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
  ],
};

/// Descriptor for `AdminListTriageQueueResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListTriageQueueResponseDescriptor =
    $convert.base64Decode(
        'ChxBZG1pbkxpc3RUcmlhZ2VRdWV1ZVJlc3BvbnNlEikKBWl0ZW1zGAEgAygLMhMucGIuQWRtaW'
        '5UcmlhZ2VJdGVtUgVpdGVtcxIUCgV0b3RhbBgCIAEoBVIFdG90YWw=');

@$core.Deprecated('Use adminGetSwapTransactionDetailRequestDescriptor instead')
const AdminGetSwapTransactionDetailRequest$json = {
  '1': 'AdminGetSwapTransactionDetailRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `AdminGetSwapTransactionDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetSwapTransactionDetailRequestDescriptor =
    $convert.base64Decode(
        'CiRBZG1pbkdldFN3YXBUcmFuc2FjdGlvbkRldGFpbFJlcXVlc3QSDgoCaWQYASABKAlSAmlk');

@$core.Deprecated('Use adminGetSwapTransactionDetailResponseDescriptor instead')
const AdminGetSwapTransactionDetailResponse$json = {
  '1': 'AdminGetSwapTransactionDetailResponse',
  '2': [
    {
      '1': 'header',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.AdminSwapTransactionListItem',
      '10': 'header'
    },
    {'1': 'quote_id', '3': 2, '4': 1, '5': 9, '10': 'quoteId'},
    {'1': 'quoted_price', '3': 3, '4': 1, '5': 9, '10': 'quotedPrice'},
    {
      '1': 'spread_minor_units',
      '3': 4,
      '4': 1,
      '5': 3,
      '10': 'spreadMinorUnits'
    },
    {'1': 'accounts_hold_id', '3': 5, '4': 1, '5': 9, '10': 'accountsHoldId'},
    {
      '1': 'float_push_reference',
      '3': 6,
      '4': 1,
      '5': 9,
      '10': 'floatPushReference'
    },
    {
      '1': 'float_pull_reference',
      '3': 7,
      '4': 1,
      '5': 9,
      '10': 'floatPullReference'
    },
    {'1': 'last_error', '3': 8, '4': 1, '5': 9, '10': 'lastError'},
    {'1': 'recon_attempts', '3': 9, '4': 1, '5': 5, '10': 'reconAttempts'},
    {'1': 'version', '3': 10, '4': 1, '5': 5, '10': 'version'},
    {
      '1': 'timeline',
      '3': 11,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminSwapTimelineEvent',
      '10': 'timeline'
    },
    {
      '1': 'delivery_last_error',
      '3': 12,
      '4': 1,
      '5': 9,
      '10': 'deliveryLastError'
    },
    {
      '1': 'settlement_last_error',
      '3': 13,
      '4': 1,
      '5': 9,
      '10': 'settlementLastError'
    },
  ],
};

/// Descriptor for `AdminGetSwapTransactionDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetSwapTransactionDetailResponseDescriptor = $convert.base64Decode(
    'CiVBZG1pbkdldFN3YXBUcmFuc2FjdGlvbkRldGFpbFJlc3BvbnNlEjgKBmhlYWRlchgBIAEoCz'
    'IgLnBiLkFkbWluU3dhcFRyYW5zYWN0aW9uTGlzdEl0ZW1SBmhlYWRlchIZCghxdW90ZV9pZBgC'
    'IAEoCVIHcXVvdGVJZBIhCgxxdW90ZWRfcHJpY2UYAyABKAlSC3F1b3RlZFByaWNlEiwKEnNwcm'
    'VhZF9taW5vcl91bml0cxgEIAEoA1IQc3ByZWFkTWlub3JVbml0cxIoChBhY2NvdW50c19ob2xk'
    'X2lkGAUgASgJUg5hY2NvdW50c0hvbGRJZBIwChRmbG9hdF9wdXNoX3JlZmVyZW5jZRgGIAEoCV'
    'ISZmxvYXRQdXNoUmVmZXJlbmNlEjAKFGZsb2F0X3B1bGxfcmVmZXJlbmNlGAcgASgJUhJmbG9h'
    'dFB1bGxSZWZlcmVuY2USHQoKbGFzdF9lcnJvchgIIAEoCVIJbGFzdEVycm9yEiUKDnJlY29uX2'
    'F0dGVtcHRzGAkgASgFUg1yZWNvbkF0dGVtcHRzEhgKB3ZlcnNpb24YCiABKAVSB3ZlcnNpb24S'
    'NgoIdGltZWxpbmUYCyADKAsyGi5wYi5BZG1pblN3YXBUaW1lbGluZUV2ZW50Ugh0aW1lbGluZR'
    'IuChNkZWxpdmVyeV9sYXN0X2Vycm9yGAwgASgJUhFkZWxpdmVyeUxhc3RFcnJvchIyChVzZXR0'
    'bGVtZW50X2xhc3RfZXJyb3IYDSABKAlSE3NldHRsZW1lbnRMYXN0RXJyb3I=');

@$core.Deprecated('Use adminSwapTimelineEventDescriptor instead')
const AdminSwapTimelineEvent$json = {
  '1': 'AdminSwapTimelineEvent',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'event_type', '3': 2, '4': 1, '5': 9, '10': 'eventType'},
    {'1': 'source', '3': 3, '4': 1, '5': 9, '10': 'source'},
    {'1': 'message', '3': 4, '4': 1, '5': 9, '10': 'message'},
    {'1': 'from_status', '3': 5, '4': 1, '5': 9, '10': 'fromStatus'},
    {'1': 'to_status', '3': 6, '4': 1, '5': 9, '10': 'toStatus'},
    {'1': 'event_data', '3': 7, '4': 1, '5': 9, '10': 'eventData'},
    {'1': 'occurred_at', '3': 8, '4': 1, '5': 9, '10': 'occurredAt'},
  ],
};

/// Descriptor for `AdminSwapTimelineEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminSwapTimelineEventDescriptor = $convert.base64Decode(
    'ChZBZG1pblN3YXBUaW1lbGluZUV2ZW50Eg4KAmlkGAEgASgJUgJpZBIdCgpldmVudF90eXBlGA'
    'IgASgJUglldmVudFR5cGUSFgoGc291cmNlGAMgASgJUgZzb3VyY2USGAoHbWVzc2FnZRgEIAEo'
    'CVIHbWVzc2FnZRIfCgtmcm9tX3N0YXR1cxgFIAEoCVIKZnJvbVN0YXR1cxIbCgl0b19zdGF0dX'
    'MYBiABKAlSCHRvU3RhdHVzEh0KCmV2ZW50X2RhdGEYByABKAlSCWV2ZW50RGF0YRIfCgtvY2N1'
    'cnJlZF9hdBgIIAEoCVIKb2NjdXJyZWRBdA==');

@$core.Deprecated('Use adminListRollbacksRequestDescriptor instead')
const AdminListRollbacksRequest$json = {
  '1': 'AdminListRollbacksRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListRollbacksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListRollbacksRequestDescriptor =
    $convert.base64Decode(
        'ChlBZG1pbkxpc3RSb2xsYmFja3NSZXF1ZXN0EhYKBnN0YXR1cxgBIAEoCVIGc3RhdHVzEhIKBH'
        'BhZ2UYAiABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYAyABKAVSB3BlclBhZ2U=');

@$core.Deprecated('Use adminRollbackListItemDescriptor instead')
const AdminRollbackListItem$json = {
  '1': 'AdminRollbackListItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'swap_transaction_id',
      '3': 2,
      '4': 1,
      '5': 9,
      '10': 'swapTransactionId'
    },
    {'1': 'user_id', '3': 3, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'status', '3': 4, '4': 1, '5': 9, '10': 'status'},
    {'1': 'reason', '3': 5, '4': 1, '5': 9, '10': 'reason'},
    {
      '1': 'provider_verification_status',
      '3': 6,
      '4': 1,
      '5': 9,
      '10': 'providerVerificationStatus'
    },
    {
      '1': 'internal_refund_status',
      '3': 7,
      '4': 1,
      '5': 9,
      '10': 'internalRefundStatus'
    },
    {'1': 'reversal_status', '3': 8, '4': 1, '5': 9, '10': 'reversalStatus'},
    {'1': 'retry_count', '3': 9, '4': 1, '5': 5, '10': 'retryCount'},
    {'1': 'max_retries', '3': 10, '4': 1, '5': 5, '10': 'maxRetries'},
    {'1': 'created_at', '3': 11, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 12, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `AdminRollbackListItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminRollbackListItemDescriptor = $convert.base64Decode(
    'ChVBZG1pblJvbGxiYWNrTGlzdEl0ZW0SDgoCaWQYASABKAlSAmlkEi4KE3N3YXBfdHJhbnNhY3'
    'Rpb25faWQYAiABKAlSEXN3YXBUcmFuc2FjdGlvbklkEhcKB3VzZXJfaWQYAyABKAlSBnVzZXJJ'
    'ZBIWCgZzdGF0dXMYBCABKAlSBnN0YXR1cxIWCgZyZWFzb24YBSABKAlSBnJlYXNvbhJAChxwcm'
    '92aWRlcl92ZXJpZmljYXRpb25fc3RhdHVzGAYgASgJUhpwcm92aWRlclZlcmlmaWNhdGlvblN0'
    'YXR1cxI0ChZpbnRlcm5hbF9yZWZ1bmRfc3RhdHVzGAcgASgJUhRpbnRlcm5hbFJlZnVuZFN0YX'
    'R1cxInCg9yZXZlcnNhbF9zdGF0dXMYCCABKAlSDnJldmVyc2FsU3RhdHVzEh8KC3JldHJ5X2Nv'
    'dW50GAkgASgFUgpyZXRyeUNvdW50Eh8KC21heF9yZXRyaWVzGAogASgFUgptYXhSZXRyaWVzEh'
    '0KCmNyZWF0ZWRfYXQYCyABKAlSCWNyZWF0ZWRBdBIdCgp1cGRhdGVkX2F0GAwgASgJUgl1cGRh'
    'dGVkQXQ=');

@$core.Deprecated('Use adminListRollbacksResponseDescriptor instead')
const AdminListRollbacksResponse$json = {
  '1': 'AdminListRollbacksResponse',
  '2': [
    {
      '1': 'rollbacks',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminRollbackListItem',
      '10': 'rollbacks'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
  ],
};

/// Descriptor for `AdminListRollbacksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListRollbacksResponseDescriptor =
    $convert.base64Decode(
        'ChpBZG1pbkxpc3RSb2xsYmFja3NSZXNwb25zZRI3Cglyb2xsYmFja3MYASADKAsyGS5wYi5BZG'
        '1pblJvbGxiYWNrTGlzdEl0ZW1SCXJvbGxiYWNrcxIUCgV0b3RhbBgCIAEoBVIFdG90YWw=');

@$core.Deprecated('Use adminRetryRollbackPhaseRequestDescriptor instead')
const AdminRetryRollbackPhaseRequest$json = {
  '1': 'AdminRetryRollbackPhaseRequest',
  '2': [
    {'1': 'rollback_id', '3': 1, '4': 1, '5': 9, '10': 'rollbackId'},
    {'1': 'phase', '3': 2, '4': 1, '5': 9, '10': 'phase'},
  ],
};

/// Descriptor for `AdminRetryRollbackPhaseRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminRetryRollbackPhaseRequestDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pblJldHJ5Um9sbGJhY2tQaGFzZVJlcXVlc3QSHwoLcm9sbGJhY2tfaWQYASABKAlSCn'
        'JvbGxiYWNrSWQSFAoFcGhhc2UYAiABKAlSBXBoYXNl');

@$core.Deprecated('Use adminRetryRollbackPhaseResponseDescriptor instead')
const AdminRetryRollbackPhaseResponse$json = {
  '1': 'AdminRetryRollbackPhaseResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `AdminRetryRollbackPhaseResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminRetryRollbackPhaseResponseDescriptor =
    $convert.base64Decode(
        'Ch9BZG1pblJldHJ5Um9sbGJhY2tQaGFzZVJlc3BvbnNlEhYKBnN0YXR1cxgBIAEoCVIGc3RhdH'
        'Vz');

@$core.Deprecated('Use adminGetRollbackDetailRequestDescriptor instead')
const AdminGetRollbackDetailRequest$json = {
  '1': 'AdminGetRollbackDetailRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `AdminGetRollbackDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetRollbackDetailRequestDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pbkdldFJvbGxiYWNrRGV0YWlsUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use adminRollbackAuditEventDescriptor instead')
const AdminRollbackAuditEvent$json = {
  '1': 'AdminRollbackAuditEvent',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'phase', '3': 2, '4': 1, '5': 9, '10': 'phase'},
    {'1': 'action', '3': 3, '4': 1, '5': 9, '10': 'action'},
    {'1': 'outcome', '3': 4, '4': 1, '5': 9, '10': 'outcome'},
    {'1': 'request_payload', '3': 5, '4': 1, '5': 9, '10': 'requestPayload'},
    {'1': 'response_payload', '3': 6, '4': 1, '5': 9, '10': 'responsePayload'},
    {'1': 'error_message', '3': 7, '4': 1, '5': 9, '10': 'errorMessage'},
    {'1': 'actor', '3': 8, '4': 1, '5': 9, '10': 'actor'},
    {'1': 'created_at', '3': 9, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `AdminRollbackAuditEvent`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminRollbackAuditEventDescriptor = $convert.base64Decode(
    'ChdBZG1pblJvbGxiYWNrQXVkaXRFdmVudBIOCgJpZBgBIAEoCVICaWQSFAoFcGhhc2UYAiABKA'
    'lSBXBoYXNlEhYKBmFjdGlvbhgDIAEoCVIGYWN0aW9uEhgKB291dGNvbWUYBCABKAlSB291dGNv'
    'bWUSJwoPcmVxdWVzdF9wYXlsb2FkGAUgASgJUg5yZXF1ZXN0UGF5bG9hZBIpChByZXNwb25zZV'
    '9wYXlsb2FkGAYgASgJUg9yZXNwb25zZVBheWxvYWQSIwoNZXJyb3JfbWVzc2FnZRgHIAEoCVIM'
    'ZXJyb3JNZXNzYWdlEhQKBWFjdG9yGAggASgJUgVhY3RvchIdCgpjcmVhdGVkX2F0GAkgASgJUg'
    'ljcmVhdGVkQXQ=');

@$core.Deprecated('Use adminGetRollbackDetailResponseDescriptor instead')
const AdminGetRollbackDetailResponse$json = {
  '1': 'AdminGetRollbackDetailResponse',
  '2': [
    {
      '1': 'header',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.AdminRollbackListItem',
      '10': 'header'
    },
    {
      '1': 'swap',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pb.AdminSwapTransactionListItem',
      '10': 'swap'
    },
    {
      '1': 'audit',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminRollbackAuditEvent',
      '10': 'audit'
    },
  ],
};

/// Descriptor for `AdminGetRollbackDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetRollbackDetailResponseDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pbkdldFJvbGxiYWNrRGV0YWlsUmVzcG9uc2USMQoGaGVhZGVyGAEgASgLMhkucGIuQW'
        'RtaW5Sb2xsYmFja0xpc3RJdGVtUgZoZWFkZXISNAoEc3dhcBgCIAEoCzIgLnBiLkFkbWluU3dh'
        'cFRyYW5zYWN0aW9uTGlzdEl0ZW1SBHN3YXASMQoFYXVkaXQYAyADKAsyGy5wYi5BZG1pblJvbG'
        'xiYWNrQXVkaXRFdmVudFIFYXVkaXQ=');

@$core.Deprecated('Use adminOrphanWebhookItemDescriptor instead')
const AdminOrphanWebhookItem$json = {
  '1': 'AdminOrphanWebhookItem',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'event_type', '3': 2, '4': 1, '5': 9, '10': 'eventType'},
    {'1': 'quidax_event_id', '3': 3, '4': 1, '5': 9, '10': 'quidaxEventId'},
    {'1': 'quidax_user_id', '3': 4, '4': 1, '5': 9, '10': 'quidaxUserId'},
    {'1': 'quidax_swap_id', '3': 5, '4': 1, '5': 9, '10': 'quidaxSwapId'},
    {'1': 'reference', '3': 6, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'market', '3': 7, '4': 1, '5': 9, '10': 'market'},
    {'1': 'side', '3': 8, '4': 1, '5': 9, '10': 'side'},
    {'1': 'amount_decimal', '3': 9, '4': 1, '5': 9, '10': 'amountDecimal'},
    {'1': 'currency', '3': 10, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'occurred_at', '3': 11, '4': 1, '5': 9, '10': 'occurredAt'},
    {'1': 'raw_payload', '3': 12, '4': 1, '5': 9, '10': 'rawPayload'},
    {'1': 'status', '3': 13, '4': 1, '5': 9, '10': 'status'},
    {'1': 'matched_swap_id', '3': 14, '4': 1, '5': 9, '10': 'matchedSwapId'},
    {'1': 'matched_at', '3': 15, '4': 1, '5': 9, '10': 'matchedAt'},
    {'1': 'matched_by', '3': 16, '4': 1, '5': 9, '10': 'matchedBy'},
    {'1': 'match_attempts', '3': 17, '4': 1, '5': 5, '10': 'matchAttempts'},
    {'1': 'next_match_at', '3': 18, '4': 1, '5': 9, '10': 'nextMatchAt'},
    {'1': 'last_match_error', '3': 19, '4': 1, '5': 9, '10': 'lastMatchError'},
    {'1': 'created_at', '3': 20, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 21, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `AdminOrphanWebhookItem`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminOrphanWebhookItemDescriptor = $convert.base64Decode(
    'ChZBZG1pbk9ycGhhbldlYmhvb2tJdGVtEg4KAmlkGAEgASgJUgJpZBIdCgpldmVudF90eXBlGA'
    'IgASgJUglldmVudFR5cGUSJgoPcXVpZGF4X2V2ZW50X2lkGAMgASgJUg1xdWlkYXhFdmVudElk'
    'EiQKDnF1aWRheF91c2VyX2lkGAQgASgJUgxxdWlkYXhVc2VySWQSJAoOcXVpZGF4X3N3YXBfaW'
    'QYBSABKAlSDHF1aWRheFN3YXBJZBIcCglyZWZlcmVuY2UYBiABKAlSCXJlZmVyZW5jZRIWCgZt'
    'YXJrZXQYByABKAlSBm1hcmtldBISCgRzaWRlGAggASgJUgRzaWRlEiUKDmFtb3VudF9kZWNpbW'
    'FsGAkgASgJUg1hbW91bnREZWNpbWFsEhoKCGN1cnJlbmN5GAogASgJUghjdXJyZW5jeRIfCgtv'
    'Y2N1cnJlZF9hdBgLIAEoCVIKb2NjdXJyZWRBdBIfCgtyYXdfcGF5bG9hZBgMIAEoCVIKcmF3UG'
    'F5bG9hZBIWCgZzdGF0dXMYDSABKAlSBnN0YXR1cxImCg9tYXRjaGVkX3N3YXBfaWQYDiABKAlS'
    'DW1hdGNoZWRTd2FwSWQSHQoKbWF0Y2hlZF9hdBgPIAEoCVIJbWF0Y2hlZEF0Eh0KCm1hdGNoZW'
    'RfYnkYECABKAlSCW1hdGNoZWRCeRIlCg5tYXRjaF9hdHRlbXB0cxgRIAEoBVINbWF0Y2hBdHRl'
    'bXB0cxIiCg1uZXh0X21hdGNoX2F0GBIgASgJUgtuZXh0TWF0Y2hBdBIoChBsYXN0X21hdGNoX2'
    'Vycm9yGBMgASgJUg5sYXN0TWF0Y2hFcnJvchIdCgpjcmVhdGVkX2F0GBQgASgJUgljcmVhdGVk'
    'QXQSHQoKdXBkYXRlZF9hdBgVIAEoCVIJdXBkYXRlZEF0');

@$core.Deprecated('Use adminListOrphanWebhooksRequestDescriptor instead')
const AdminListOrphanWebhooksRequest$json = {
  '1': 'AdminListOrphanWebhooksRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListOrphanWebhooksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListOrphanWebhooksRequestDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pbkxpc3RPcnBoYW5XZWJob29rc1JlcXVlc3QSFgoGc3RhdHVzGAEgASgJUgZzdGF0dX'
        'MSEgoEcGFnZRgCIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgDIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use adminListOrphanWebhooksResponseDescriptor instead')
const AdminListOrphanWebhooksResponse$json = {
  '1': 'AdminListOrphanWebhooksResponse',
  '2': [
    {
      '1': 'orphans',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminOrphanWebhookItem',
      '10': 'orphans'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
  ],
};

/// Descriptor for `AdminListOrphanWebhooksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListOrphanWebhooksResponseDescriptor =
    $convert.base64Decode(
        'Ch9BZG1pbkxpc3RPcnBoYW5XZWJob29rc1Jlc3BvbnNlEjQKB29ycGhhbnMYASADKAsyGi5wYi'
        '5BZG1pbk9ycGhhbldlYmhvb2tJdGVtUgdvcnBoYW5zEhQKBXRvdGFsGAIgASgFUgV0b3RhbA==');

@$core.Deprecated('Use adminDropOrphanWebhookRequestDescriptor instead')
const AdminDropOrphanWebhookRequest$json = {
  '1': 'AdminDropOrphanWebhookRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `AdminDropOrphanWebhookRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminDropOrphanWebhookRequestDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pbkRyb3BPcnBoYW5XZWJob29rUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSFgoGcmVhc2'
        '9uGAIgASgJUgZyZWFzb24=');

@$core.Deprecated('Use adminDropOrphanWebhookResponseDescriptor instead')
const AdminDropOrphanWebhookResponse$json = {
  '1': 'AdminDropOrphanWebhookResponse',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `AdminDropOrphanWebhookResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminDropOrphanWebhookResponseDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pbkRyb3BPcnBoYW5XZWJob29rUmVzcG9uc2USFgoGc3RhdHVzGAEgASgJUgZzdGF0dX'
        'M=');

@$core.Deprecated('Use adminGetQuidaxConfigRequestDescriptor instead')
const AdminGetQuidaxConfigRequest$json = {
  '1': 'AdminGetQuidaxConfigRequest',
};

/// Descriptor for `AdminGetQuidaxConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetQuidaxConfigRequestDescriptor =
    $convert.base64Decode('ChtBZG1pbkdldFF1aWRheENvbmZpZ1JlcXVlc3Q=');

@$core.Deprecated('Use adminQuidaxConfigEntryDescriptor instead')
const AdminQuidaxConfigEntry$json = {
  '1': 'AdminQuidaxConfigEntry',
  '2': [
    {'1': 'setting_key', '3': 1, '4': 1, '5': 9, '10': 'settingKey'},
    {'1': 'setting_value', '3': 2, '4': 1, '5': 9, '10': 'settingValue'},
    {'1': 'description', '3': 3, '4': 1, '5': 9, '10': 'description'},
    {'1': 'updated_at', '3': 4, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `AdminQuidaxConfigEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminQuidaxConfigEntryDescriptor = $convert.base64Decode(
    'ChZBZG1pblF1aWRheENvbmZpZ0VudHJ5Eh8KC3NldHRpbmdfa2V5GAEgASgJUgpzZXR0aW5nS2'
    'V5EiMKDXNldHRpbmdfdmFsdWUYAiABKAlSDHNldHRpbmdWYWx1ZRIgCgtkZXNjcmlwdGlvbhgD'
    'IAEoCVILZGVzY3JpcHRpb24SHQoKdXBkYXRlZF9hdBgEIAEoCVIJdXBkYXRlZEF0');

@$core.Deprecated('Use adminGetQuidaxConfigResponseDescriptor instead')
const AdminGetQuidaxConfigResponse$json = {
  '1': 'AdminGetQuidaxConfigResponse',
  '2': [
    {
      '1': 'settings',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminQuidaxConfigEntry',
      '10': 'settings'
    },
  ],
};

/// Descriptor for `AdminGetQuidaxConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetQuidaxConfigResponseDescriptor =
    $convert.base64Decode(
        'ChxBZG1pbkdldFF1aWRheENvbmZpZ1Jlc3BvbnNlEjYKCHNldHRpbmdzGAEgAygLMhoucGIuQW'
        'RtaW5RdWlkYXhDb25maWdFbnRyeVIIc2V0dGluZ3M=');

@$core.Deprecated('Use adminUpdateQuidaxConfigRequestDescriptor instead')
const AdminUpdateQuidaxConfigRequest$json = {
  '1': 'AdminUpdateQuidaxConfigRequest',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
};

/// Descriptor for `AdminUpdateQuidaxConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminUpdateQuidaxConfigRequestDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pblVwZGF0ZVF1aWRheENvbmZpZ1JlcXVlc3QSEAoDa2V5GAEgASgJUgNrZXkSFAoFdm'
        'FsdWUYAiABKAlSBXZhbHVl');

@$core.Deprecated('Use adminUpdateQuidaxConfigResponseDescriptor instead')
const AdminUpdateQuidaxConfigResponse$json = {
  '1': 'AdminUpdateQuidaxConfigResponse',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
};

/// Descriptor for `AdminUpdateQuidaxConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminUpdateQuidaxConfigResponseDescriptor =
    $convert.base64Decode(
        'Ch9BZG1pblVwZGF0ZVF1aWRheENvbmZpZ1Jlc3BvbnNlEhAKA2tleRgBIAEoCVIDa2V5EhQKBX'
        'ZhbHVlGAIgASgJUgV2YWx1ZQ==');

@$core.Deprecated('Use adminQuidaxSubAccountDescriptor instead')
const AdminQuidaxSubAccount$json = {
  '1': 'AdminQuidaxSubAccount',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'quidax_user_id', '3': 3, '4': 1, '5': 9, '10': 'quidaxUserId'},
    {'1': 'quidax_sn', '3': 4, '4': 1, '5': 9, '10': 'quidaxSn'},
    {'1': 'email', '3': 5, '4': 1, '5': 9, '10': 'email'},
    {'1': 'first_name', '3': 6, '4': 1, '5': 9, '10': 'firstName'},
    {'1': 'last_name', '3': 7, '4': 1, '5': 9, '10': 'lastName'},
    {'1': 'created_at', '3': 8, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 9, '4': 1, '5': 9, '10': 'updatedAt'},
    {'1': 'wallet_count', '3': 10, '4': 1, '5': 5, '10': 'walletCount'},
    {
      '1': 'recent_swap_count',
      '3': 11,
      '4': 1,
      '5': 5,
      '10': 'recentSwapCount'
    },
  ],
};

/// Descriptor for `AdminQuidaxSubAccount`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminQuidaxSubAccountDescriptor = $convert.base64Decode(
    'ChVBZG1pblF1aWRheFN1YkFjY291bnQSDgoCaWQYASABKAlSAmlkEhcKB3VzZXJfaWQYAiABKA'
    'lSBnVzZXJJZBIkCg5xdWlkYXhfdXNlcl9pZBgDIAEoCVIMcXVpZGF4VXNlcklkEhsKCXF1aWRh'
    'eF9zbhgEIAEoCVIIcXVpZGF4U24SFAoFZW1haWwYBSABKAlSBWVtYWlsEh0KCmZpcnN0X25hbW'
    'UYBiABKAlSCWZpcnN0TmFtZRIbCglsYXN0X25hbWUYByABKAlSCGxhc3ROYW1lEh0KCmNyZWF0'
    'ZWRfYXQYCCABKAlSCWNyZWF0ZWRBdBIdCgp1cGRhdGVkX2F0GAkgASgJUgl1cGRhdGVkQXQSIQ'
    'oMd2FsbGV0X2NvdW50GAogASgFUgt3YWxsZXRDb3VudBIqChFyZWNlbnRfc3dhcF9jb3VudBgL'
    'IAEoBVIPcmVjZW50U3dhcENvdW50');

@$core.Deprecated('Use adminGetSubAccountRequestDescriptor instead')
const AdminGetSubAccountRequest$json = {
  '1': 'AdminGetSubAccountRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'quidax_user_id', '3': 2, '4': 1, '5': 9, '10': 'quidaxUserId'},
    {'1': 'email', '3': 3, '4': 1, '5': 9, '10': 'email'},
  ],
};

/// Descriptor for `AdminGetSubAccountRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetSubAccountRequestDescriptor = $convert.base64Decode(
    'ChlBZG1pbkdldFN1YkFjY291bnRSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZBIkCg'
    '5xdWlkYXhfdXNlcl9pZBgCIAEoCVIMcXVpZGF4VXNlcklkEhQKBWVtYWlsGAMgASgJUgVlbWFp'
    'bA==');

@$core.Deprecated('Use adminGetSubAccountResponseDescriptor instead')
const AdminGetSubAccountResponse$json = {
  '1': 'AdminGetSubAccountResponse',
  '2': [
    {
      '1': 'sub_account',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.AdminQuidaxSubAccount',
      '10': 'subAccount'
    },
    {'1': 'found', '3': 2, '4': 1, '5': 8, '10': 'found'},
  ],
};

/// Descriptor for `AdminGetSubAccountResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetSubAccountResponseDescriptor =
    $convert.base64Decode(
        'ChpBZG1pbkdldFN1YkFjY291bnRSZXNwb25zZRI6CgtzdWJfYWNjb3VudBgBIAEoCzIZLnBiLk'
        'FkbWluUXVpZGF4U3ViQWNjb3VudFIKc3ViQWNjb3VudBIUCgVmb3VuZBgCIAEoCFIFZm91bmQ=');

@$core.Deprecated('Use adminListSubAccountsRequestDescriptor instead')
const AdminListSubAccountsRequest$json = {
  '1': 'AdminListSubAccountsRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 2, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'query', '3': 3, '4': 1, '5': 9, '10': 'query'},
  ],
};

/// Descriptor for `AdminListSubAccountsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListSubAccountsRequestDescriptor =
    $convert.base64Decode(
        'ChtBZG1pbkxpc3RTdWJBY2NvdW50c1JlcXVlc3QSEgoEcGFnZRgBIAEoBVIEcGFnZRIZCghwZX'
        'JfcGFnZRgCIAEoBVIHcGVyUGFnZRIUCgVxdWVyeRgDIAEoCVIFcXVlcnk=');

@$core.Deprecated('Use adminListSubAccountsResponseDescriptor instead')
const AdminListSubAccountsResponse$json = {
  '1': 'AdminListSubAccountsResponse',
  '2': [
    {
      '1': 'sub_accounts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminQuidaxSubAccount',
      '10': 'subAccounts'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 3, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListSubAccountsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListSubAccountsResponseDescriptor =
    $convert.base64Decode(
        'ChxBZG1pbkxpc3RTdWJBY2NvdW50c1Jlc3BvbnNlEjwKDHN1Yl9hY2NvdW50cxgBIAMoCzIZLn'
        'BiLkFkbWluUXVpZGF4U3ViQWNjb3VudFILc3ViQWNjb3VudHMSFAoFdG90YWwYAiABKANSBXRv'
        'dGFsEhIKBHBhZ2UYAyABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYBCABKAVSB3BlclBhZ2U=');

@$core.Deprecated('Use adminQuidaxDepositDescriptor instead')
const AdminQuidaxDeposit$json = {
  '1': 'AdminQuidaxDeposit',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'provider_event_id', '3': 2, '4': 1, '5': 9, '10': 'providerEventId'},
    {'1': 'quidax_deposit_id', '3': 3, '4': 1, '5': 9, '10': 'quidaxDepositId'},
    {
      '1': 'lazervault_user_id',
      '3': 4,
      '4': 1,
      '5': 9,
      '10': 'lazervaultUserId'
    },
    {'1': 'quidax_user_id', '3': 5, '4': 1, '5': 9, '10': 'quidaxUserId'},
    {'1': 'type', '3': 6, '4': 1, '5': 9, '10': 'type'},
    {'1': 'currency', '3': 7, '4': 1, '5': 9, '10': 'currency'},
    {
      '1': 'amount_minor_units',
      '3': 8,
      '4': 1,
      '5': 3,
      '10': 'amountMinorUnits'
    },
    {'1': 'amount_decimal', '3': 9, '4': 1, '5': 9, '10': 'amountDecimal'},
    {'1': 'fee_minor_units', '3': 10, '4': 1, '5': 3, '10': 'feeMinorUnits'},
    {'1': 'status', '3': 11, '4': 1, '5': 9, '10': 'status'},
    {'1': 'txid', '3': 12, '4': 1, '5': 9, '10': 'txid'},
    {'1': 'address', '3': 13, '4': 1, '5': 9, '10': 'address'},
    {'1': 'network', '3': 14, '4': 1, '5': 9, '10': 'network'},
    {'1': 'confirmations', '3': 15, '4': 1, '5': 5, '10': 'confirmations'},
    {
      '1': 'required_confirmations',
      '3': 16,
      '4': 1,
      '5': 5,
      '10': 'requiredConfirmations'
    },
    {'1': 'failure_reason', '3': 17, '4': 1, '5': 9, '10': 'failureReason'},
    {'1': 'created_at', '3': 18, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 19, '4': 1, '5': 9, '10': 'updatedAt'},
    {'1': 'done_at', '3': 20, '4': 1, '5': 9, '10': 'doneAt'},
  ],
};

/// Descriptor for `AdminQuidaxDeposit`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminQuidaxDepositDescriptor = $convert.base64Decode(
    'ChJBZG1pblF1aWRheERlcG9zaXQSDgoCaWQYASABKAlSAmlkEioKEXByb3ZpZGVyX2V2ZW50X2'
    'lkGAIgASgJUg9wcm92aWRlckV2ZW50SWQSKgoRcXVpZGF4X2RlcG9zaXRfaWQYAyABKAlSD3F1'
    'aWRheERlcG9zaXRJZBIsChJsYXplcnZhdWx0X3VzZXJfaWQYBCABKAlSEGxhemVydmF1bHRVc2'
    'VySWQSJAoOcXVpZGF4X3VzZXJfaWQYBSABKAlSDHF1aWRheFVzZXJJZBISCgR0eXBlGAYgASgJ'
    'UgR0eXBlEhoKCGN1cnJlbmN5GAcgASgJUghjdXJyZW5jeRIsChJhbW91bnRfbWlub3JfdW5pdH'
    'MYCCABKANSEGFtb3VudE1pbm9yVW5pdHMSJQoOYW1vdW50X2RlY2ltYWwYCSABKAlSDWFtb3Vu'
    'dERlY2ltYWwSJgoPZmVlX21pbm9yX3VuaXRzGAogASgDUg1mZWVNaW5vclVuaXRzEhYKBnN0YX'
    'R1cxgLIAEoCVIGc3RhdHVzEhIKBHR4aWQYDCABKAlSBHR4aWQSGAoHYWRkcmVzcxgNIAEoCVIH'
    'YWRkcmVzcxIYCgduZXR3b3JrGA4gASgJUgduZXR3b3JrEiQKDWNvbmZpcm1hdGlvbnMYDyABKA'
    'VSDWNvbmZpcm1hdGlvbnMSNQoWcmVxdWlyZWRfY29uZmlybWF0aW9ucxgQIAEoBVIVcmVxdWly'
    'ZWRDb25maXJtYXRpb25zEiUKDmZhaWx1cmVfcmVhc29uGBEgASgJUg1mYWlsdXJlUmVhc29uEh'
    '0KCmNyZWF0ZWRfYXQYEiABKAlSCWNyZWF0ZWRBdBIdCgp1cGRhdGVkX2F0GBMgASgJUgl1cGRh'
    'dGVkQXQSFwoHZG9uZV9hdBgUIAEoCVIGZG9uZUF0');

@$core.Deprecated('Use adminListDepositsRequestDescriptor instead')
const AdminListDepositsRequest$json = {
  '1': 'AdminListDepositsRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'user_id', '3': 3, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'type', '3': 4, '4': 1, '5': 9, '10': 'type'},
    {'1': 'page', '3': 5, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 6, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListDepositsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListDepositsRequestDescriptor = $convert.base64Decode(
    'ChhBZG1pbkxpc3REZXBvc2l0c1JlcXVlc3QSFgoGc3RhdHVzGAEgASgJUgZzdGF0dXMSGgoIY3'
    'VycmVuY3kYAiABKAlSCGN1cnJlbmN5EhcKB3VzZXJfaWQYAyABKAlSBnVzZXJJZBISCgR0eXBl'
    'GAQgASgJUgR0eXBlEhIKBHBhZ2UYBSABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYBiABKAVSB3Blcl'
    'BhZ2U=');

@$core.Deprecated('Use adminListDepositsResponseDescriptor instead')
const AdminListDepositsResponse$json = {
  '1': 'AdminListDepositsResponse',
  '2': [
    {
      '1': 'deposits',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminQuidaxDeposit',
      '10': 'deposits'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 3, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListDepositsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListDepositsResponseDescriptor = $convert.base64Decode(
    'ChlBZG1pbkxpc3REZXBvc2l0c1Jlc3BvbnNlEjIKCGRlcG9zaXRzGAEgAygLMhYucGIuQWRtaW'
    '5RdWlkYXhEZXBvc2l0UghkZXBvc2l0cxIUCgV0b3RhbBgCIAEoA1IFdG90YWwSEgoEcGFnZRgD'
    'IAEoBVIEcGFnZRIZCghwZXJfcGFnZRgEIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use adminQuidaxWithdrawalDescriptor instead')
const AdminQuidaxWithdrawal$json = {
  '1': 'AdminQuidaxWithdrawal',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'reference', '3': 2, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'direction', '3': 3, '4': 1, '5': 9, '10': 'direction'},
    {'1': 'currency', '3': 4, '4': 1, '5': 9, '10': 'currency'},
    {
      '1': 'amount_minor_units',
      '3': 5,
      '4': 1,
      '5': 3,
      '10': 'amountMinorUnits'
    },
    {'1': 'source_quidax_uid', '3': 6, '4': 1, '5': 9, '10': 'sourceQuidaxUid'},
    {'1': 'target_fund_uid', '3': 7, '4': 1, '5': 9, '10': 'targetFundUid'},
    {'1': 'network', '3': 8, '4': 1, '5': 9, '10': 'network'},
    {'1': 'status', '3': 9, '4': 1, '5': 9, '10': 'status'},
    {'1': 'fail_reason', '3': 10, '4': 1, '5': 9, '10': 'failReason'},
    {
      '1': 'quidax_withdraw_id',
      '3': 11,
      '4': 1,
      '5': 9,
      '10': 'quidaxWithdrawId'
    },
    {'1': 'related_user_id', '3': 12, '4': 1, '5': 9, '10': 'relatedUserId'},
    {'1': 'related_swap_id', '3': 13, '4': 1, '5': 9, '10': 'relatedSwapId'},
    {'1': 'recon_attempts', '3': 14, '4': 1, '5': 5, '10': 'reconAttempts'},
    {'1': 'submitted_at', '3': 15, '4': 1, '5': 9, '10': 'submittedAt'},
    {'1': 'done_at', '3': 16, '4': 1, '5': 9, '10': 'doneAt'},
    {'1': 'created_at', '3': 17, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 18, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `AdminQuidaxWithdrawal`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminQuidaxWithdrawalDescriptor = $convert.base64Decode(
    'ChVBZG1pblF1aWRheFdpdGhkcmF3YWwSDgoCaWQYASABKAlSAmlkEhwKCXJlZmVyZW5jZRgCIA'
    'EoCVIJcmVmZXJlbmNlEhwKCWRpcmVjdGlvbhgDIAEoCVIJZGlyZWN0aW9uEhoKCGN1cnJlbmN5'
    'GAQgASgJUghjdXJyZW5jeRIsChJhbW91bnRfbWlub3JfdW5pdHMYBSABKANSEGFtb3VudE1pbm'
    '9yVW5pdHMSKgoRc291cmNlX3F1aWRheF91aWQYBiABKAlSD3NvdXJjZVF1aWRheFVpZBImCg90'
    'YXJnZXRfZnVuZF91aWQYByABKAlSDXRhcmdldEZ1bmRVaWQSGAoHbmV0d29yaxgIIAEoCVIHbm'
    'V0d29yaxIWCgZzdGF0dXMYCSABKAlSBnN0YXR1cxIfCgtmYWlsX3JlYXNvbhgKIAEoCVIKZmFp'
    'bFJlYXNvbhIsChJxdWlkYXhfd2l0aGRyYXdfaWQYCyABKAlSEHF1aWRheFdpdGhkcmF3SWQSJg'
    'oPcmVsYXRlZF91c2VyX2lkGAwgASgJUg1yZWxhdGVkVXNlcklkEiYKD3JlbGF0ZWRfc3dhcF9p'
    'ZBgNIAEoCVINcmVsYXRlZFN3YXBJZBIlCg5yZWNvbl9hdHRlbXB0cxgOIAEoBVINcmVjb25BdH'
    'RlbXB0cxIhCgxzdWJtaXR0ZWRfYXQYDyABKAlSC3N1Ym1pdHRlZEF0EhcKB2RvbmVfYXQYECAB'
    'KAlSBmRvbmVBdBIdCgpjcmVhdGVkX2F0GBEgASgJUgljcmVhdGVkQXQSHQoKdXBkYXRlZF9hdB'
    'gSIAEoCVIJdXBkYXRlZEF0');

@$core.Deprecated('Use adminListWithdrawalsRequestDescriptor instead')
const AdminListWithdrawalsRequest$json = {
  '1': 'AdminListWithdrawalsRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'direction', '3': 3, '4': 1, '5': 9, '10': 'direction'},
    {'1': 'page', '3': 4, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 5, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListWithdrawalsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListWithdrawalsRequestDescriptor =
    $convert.base64Decode(
        'ChtBZG1pbkxpc3RXaXRoZHJhd2Fsc1JlcXVlc3QSFgoGc3RhdHVzGAEgASgJUgZzdGF0dXMSGg'
        'oIY3VycmVuY3kYAiABKAlSCGN1cnJlbmN5EhwKCWRpcmVjdGlvbhgDIAEoCVIJZGlyZWN0aW9u'
        'EhIKBHBhZ2UYBCABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYBSABKAVSB3BlclBhZ2U=');

@$core.Deprecated('Use adminListWithdrawalsResponseDescriptor instead')
const AdminListWithdrawalsResponse$json = {
  '1': 'AdminListWithdrawalsResponse',
  '2': [
    {
      '1': 'withdrawals',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminQuidaxWithdrawal',
      '10': 'withdrawals'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 3, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListWithdrawalsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListWithdrawalsResponseDescriptor =
    $convert.base64Decode(
        'ChxBZG1pbkxpc3RXaXRoZHJhd2Fsc1Jlc3BvbnNlEjsKC3dpdGhkcmF3YWxzGAEgAygLMhkucG'
        'IuQWRtaW5RdWlkYXhXaXRoZHJhd2FsUgt3aXRoZHJhd2FscxIUCgV0b3RhbBgCIAEoA1IFdG90'
        'YWwSEgoEcGFnZRgDIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgEIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use adminCryptoUserWithdrawalDescriptor instead')
const AdminCryptoUserWithdrawal$json = {
  '1': 'AdminCryptoUserWithdrawal',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'reference', '3': 3, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'recipient_type', '3': 4, '4': 1, '5': 9, '10': 'recipientType'},
    {'1': 'currency', '3': 5, '4': 1, '5': 9, '10': 'currency'},
    {
      '1': 'amount_minor_units',
      '3': 6,
      '4': 1,
      '5': 3,
      '10': 'amountMinorUnits'
    },
    {'1': 'fee_minor_units', '3': 7, '4': 1, '5': 3, '10': 'feeMinorUnits'},
    {
      '1': 'fiat_fee_minor_units',
      '3': 8,
      '4': 1,
      '5': 3,
      '10': 'fiatFeeMinorUnits'
    },
    {'1': 'fiat_fee_currency', '3': 9, '4': 1, '5': 9, '10': 'fiatFeeCurrency'},
    {'1': 'network', '3': 10, '4': 1, '5': 9, '10': 'network'},
    {'1': 'status', '3': 11, '4': 1, '5': 9, '10': 'status'},
    {'1': 'fail_reason', '3': 12, '4': 1, '5': 9, '10': 'failReason'},
    {
      '1': 'quidax_withdraw_id',
      '3': 13,
      '4': 1,
      '5': 9,
      '10': 'quidaxWithdrawId'
    },
    {'1': 'created_at', '3': 14, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'submitted_at', '3': 15, '4': 1, '5': 9, '10': 'submittedAt'},
    {'1': 'done_at', '3': 16, '4': 1, '5': 9, '10': 'doneAt'},
    {
      '1': 'recipient_user_id',
      '3': 17,
      '4': 1,
      '5': 9,
      '10': 'recipientUserId'
    },
    {
      '1': 'recipient_username',
      '3': 18,
      '4': 1,
      '5': 9,
      '10': 'recipientUsername'
    },
  ],
};

/// Descriptor for `AdminCryptoUserWithdrawal`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminCryptoUserWithdrawalDescriptor = $convert.base64Decode(
    'ChlBZG1pbkNyeXB0b1VzZXJXaXRoZHJhd2FsEg4KAmlkGAEgASgJUgJpZBIXCgd1c2VyX2lkGA'
    'IgASgJUgZ1c2VySWQSHAoJcmVmZXJlbmNlGAMgASgJUglyZWZlcmVuY2USJQoOcmVjaXBpZW50'
    'X3R5cGUYBCABKAlSDXJlY2lwaWVudFR5cGUSGgoIY3VycmVuY3kYBSABKAlSCGN1cnJlbmN5Ei'
    'wKEmFtb3VudF9taW5vcl91bml0cxgGIAEoA1IQYW1vdW50TWlub3JVbml0cxImCg9mZWVfbWlu'
    'b3JfdW5pdHMYByABKANSDWZlZU1pbm9yVW5pdHMSLwoUZmlhdF9mZWVfbWlub3JfdW5pdHMYCC'
    'ABKANSEWZpYXRGZWVNaW5vclVuaXRzEioKEWZpYXRfZmVlX2N1cnJlbmN5GAkgASgJUg9maWF0'
    'RmVlQ3VycmVuY3kSGAoHbmV0d29yaxgKIAEoCVIHbmV0d29yaxIWCgZzdGF0dXMYCyABKAlSBn'
    'N0YXR1cxIfCgtmYWlsX3JlYXNvbhgMIAEoCVIKZmFpbFJlYXNvbhIsChJxdWlkYXhfd2l0aGRy'
    'YXdfaWQYDSABKAlSEHF1aWRheFdpdGhkcmF3SWQSHQoKY3JlYXRlZF9hdBgOIAEoCVIJY3JlYX'
    'RlZEF0EiEKDHN1Ym1pdHRlZF9hdBgPIAEoCVILc3VibWl0dGVkQXQSFwoHZG9uZV9hdBgQIAEo'
    'CVIGZG9uZUF0EioKEXJlY2lwaWVudF91c2VyX2lkGBEgASgJUg9yZWNpcGllbnRVc2VySWQSLQ'
    'oScmVjaXBpZW50X3VzZXJuYW1lGBIgASgJUhFyZWNpcGllbnRVc2VybmFtZQ==');

@$core.Deprecated('Use adminListUserWithdrawalsRequestDescriptor instead')
const AdminListUserWithdrawalsRequest$json = {
  '1': 'AdminListUserWithdrawalsRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'user_id', '3': 3, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'page', '3': 4, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 5, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListUserWithdrawalsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListUserWithdrawalsRequestDescriptor =
    $convert.base64Decode(
        'Ch9BZG1pbkxpc3RVc2VyV2l0aGRyYXdhbHNSZXF1ZXN0EhYKBnN0YXR1cxgBIAEoCVIGc3RhdH'
        'VzEhoKCGN1cnJlbmN5GAIgASgJUghjdXJyZW5jeRIXCgd1c2VyX2lkGAMgASgJUgZ1c2VySWQS'
        'EgoEcGFnZRgEIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgFIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use adminListUserWithdrawalsResponseDescriptor instead')
const AdminListUserWithdrawalsResponse$json = {
  '1': 'AdminListUserWithdrawalsResponse',
  '2': [
    {
      '1': 'withdrawals',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminCryptoUserWithdrawal',
      '10': 'withdrawals'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 3, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListUserWithdrawalsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListUserWithdrawalsResponseDescriptor =
    $convert.base64Decode(
        'CiBBZG1pbkxpc3RVc2VyV2l0aGRyYXdhbHNSZXNwb25zZRI/Cgt3aXRoZHJhd2FscxgBIAMoCz'
        'IdLnBiLkFkbWluQ3J5cHRvVXNlcldpdGhkcmF3YWxSC3dpdGhkcmF3YWxzEhQKBXRvdGFsGAIg'
        'ASgDUgV0b3RhbBISCgRwYWdlGAMgASgFUgRwYWdlEhkKCHBlcl9wYWdlGAQgASgFUgdwZXJQYW'
        'dl');

@$core.Deprecated('Use adminWalletAddressDescriptor instead')
const AdminWalletAddress$json = {
  '1': 'AdminWalletAddress',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'currency', '3': 3, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 4, '4': 1, '5': 9, '10': 'network'},
    {'1': 'address', '3': 5, '4': 1, '5': 9, '10': 'address'},
    {'1': 'destination_tag', '3': 6, '4': 1, '5': 9, '10': 'destinationTag'},
    {'1': 'creation_status', '3': 7, '4': 1, '5': 9, '10': 'creationStatus'},
    {'1': 'is_active', '3': 8, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'created_at', '3': 9, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 10, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `AdminWalletAddress`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminWalletAddressDescriptor = $convert.base64Decode(
    'ChJBZG1pbldhbGxldEFkZHJlc3MSDgoCaWQYASABKAlSAmlkEhcKB3VzZXJfaWQYAiABKAlSBn'
    'VzZXJJZBIaCghjdXJyZW5jeRgDIAEoCVIIY3VycmVuY3kSGAoHbmV0d29yaxgEIAEoCVIHbmV0'
    'd29yaxIYCgdhZGRyZXNzGAUgASgJUgdhZGRyZXNzEicKD2Rlc3RpbmF0aW9uX3RhZxgGIAEoCV'
    'IOZGVzdGluYXRpb25UYWcSJwoPY3JlYXRpb25fc3RhdHVzGAcgASgJUg5jcmVhdGlvblN0YXR1'
    'cxIbCglpc19hY3RpdmUYCCABKAhSCGlzQWN0aXZlEh0KCmNyZWF0ZWRfYXQYCSABKAlSCWNyZW'
    'F0ZWRBdBIdCgp1cGRhdGVkX2F0GAogASgJUgl1cGRhdGVkQXQ=');

@$core.Deprecated('Use adminListWalletAddressesRequestDescriptor instead')
const AdminListWalletAddressesRequest$json = {
  '1': 'AdminListWalletAddressesRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 3, '4': 1, '5': 9, '10': 'network'},
    {'1': 'page', '3': 4, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 5, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListWalletAddressesRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListWalletAddressesRequestDescriptor =
    $convert.base64Decode(
        'Ch9BZG1pbkxpc3RXYWxsZXRBZGRyZXNzZXNSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZX'
        'JJZBIaCghjdXJyZW5jeRgCIAEoCVIIY3VycmVuY3kSGAoHbmV0d29yaxgDIAEoCVIHbmV0d29y'
        'axISCgRwYWdlGAQgASgFUgRwYWdlEhkKCHBlcl9wYWdlGAUgASgFUgdwZXJQYWdl');

@$core.Deprecated('Use adminListWalletAddressesResponseDescriptor instead')
const AdminListWalletAddressesResponse$json = {
  '1': 'AdminListWalletAddressesResponse',
  '2': [
    {
      '1': 'addresses',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminWalletAddress',
      '10': 'addresses'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 3, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListWalletAddressesResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListWalletAddressesResponseDescriptor =
    $convert.base64Decode(
        'CiBBZG1pbkxpc3RXYWxsZXRBZGRyZXNzZXNSZXNwb25zZRI0CglhZGRyZXNzZXMYASADKAsyFi'
        '5wYi5BZG1pbldhbGxldEFkZHJlc3NSCWFkZHJlc3NlcxIUCgV0b3RhbBgCIAEoA1IFdG90YWwS'
        'EgoEcGFnZRgDIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgEIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use createSwapQuoteRequestDescriptor instead')
const CreateSwapQuoteRequest$json = {
  '1': 'CreateSwapQuoteRequest',
  '2': [
    {'1': 'account_id', '3': 1, '4': 1, '5': 9, '10': 'accountId'},
    {'1': 'side', '3': 2, '4': 1, '5': 9, '10': 'side'},
    {'1': 'from_currency', '3': 3, '4': 1, '5': 9, '10': 'fromCurrency'},
    {'1': 'to_currency', '3': 4, '4': 1, '5': 9, '10': 'toCurrency'},
    {
      '1': 'from_amount_minor_units',
      '3': 5,
      '4': 1,
      '5': 3,
      '10': 'fromAmountMinorUnits'
    },
    {
      '1': 'to_amount_minor_units',
      '3': 6,
      '4': 1,
      '5': 3,
      '10': 'toAmountMinorUnits'
    },
    {'1': 'client_intent_id', '3': 7, '4': 1, '5': 9, '10': 'clientIntentId'},
    {'1': 'description', '3': 8, '4': 1, '5': 9, '10': 'description'},
  ],
};

/// Descriptor for `CreateSwapQuoteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createSwapQuoteRequestDescriptor = $convert.base64Decode(
    'ChZDcmVhdGVTd2FwUXVvdGVSZXF1ZXN0Eh0KCmFjY291bnRfaWQYASABKAlSCWFjY291bnRJZB'
    'ISCgRzaWRlGAIgASgJUgRzaWRlEiMKDWZyb21fY3VycmVuY3kYAyABKAlSDGZyb21DdXJyZW5j'
    'eRIfCgt0b19jdXJyZW5jeRgEIAEoCVIKdG9DdXJyZW5jeRI1Chdmcm9tX2Ftb3VudF9taW5vcl'
    '91bml0cxgFIAEoA1IUZnJvbUFtb3VudE1pbm9yVW5pdHMSMQoVdG9fYW1vdW50X21pbm9yX3Vu'
    'aXRzGAYgASgDUhJ0b0Ftb3VudE1pbm9yVW5pdHMSKAoQY2xpZW50X2ludGVudF9pZBgHIAEoCV'
    'IOY2xpZW50SW50ZW50SWQSIAoLZGVzY3JpcHRpb24YCCABKAlSC2Rlc2NyaXB0aW9u');

@$core.Deprecated('Use createSwapQuoteResponseDescriptor instead')
const CreateSwapQuoteResponse$json = {
  '1': 'CreateSwapQuoteResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'reference', '3': 2, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'quote_id', '3': 3, '4': 1, '5': 9, '10': 'quoteId'},
    {'1': 'expires_at', '3': 4, '4': 1, '5': 9, '10': 'expiresAt'},
    {'1': 'from_currency', '3': 5, '4': 1, '5': 9, '10': 'fromCurrency'},
    {'1': 'to_currency', '3': 6, '4': 1, '5': 9, '10': 'toCurrency'},
    {'1': 'from_amount', '3': 7, '4': 1, '5': 9, '10': 'fromAmount'},
    {'1': 'to_amount', '3': 8, '4': 1, '5': 9, '10': 'toAmount'},
    {'1': 'quoted_price', '3': 9, '4': 1, '5': 9, '10': 'quotedPrice'},
    {'1': 'spread_bps', '3': 10, '4': 1, '5': 5, '10': 'spreadBps'},
    {
      '1': 'spread_minor_units',
      '3': 11,
      '4': 1,
      '5': 3,
      '10': 'spreadMinorUnits'
    },
    {
      '1': 'is_idempotent_hit',
      '3': 12,
      '4': 1,
      '5': 8,
      '10': 'isIdempotentHit'
    },
    {'1': 'route_kind', '3': 13, '4': 1, '5': 9, '10': 'routeKind'},
    {
      '1': 'intermediate_currency',
      '3': 14,
      '4': 1,
      '5': 9,
      '10': 'intermediateCurrency'
    },
    {'1': 'leg_1_quote_id', '3': 15, '4': 1, '5': 9, '10': 'leg1QuoteId'},
    {
      '1': 'leg_1_from_currency',
      '3': 16,
      '4': 1,
      '5': 9,
      '10': 'leg1FromCurrency'
    },
    {'1': 'leg_1_to_currency', '3': 17, '4': 1, '5': 9, '10': 'leg1ToCurrency'},
    {'1': 'leg_1_from_amount', '3': 18, '4': 1, '5': 9, '10': 'leg1FromAmount'},
    {'1': 'leg_1_to_amount', '3': 19, '4': 1, '5': 9, '10': 'leg1ToAmount'},
    {
      '1': 'leg_1_quoted_price',
      '3': 20,
      '4': 1,
      '5': 9,
      '10': 'leg1QuotedPrice'
    },
    {'1': 'leg_1_spread_bps', '3': 21, '4': 1, '5': 5, '10': 'leg1SpreadBps'},
    {'1': 'leg_2_quote_id', '3': 22, '4': 1, '5': 9, '10': 'leg2QuoteId'},
    {
      '1': 'leg_2_from_currency',
      '3': 23,
      '4': 1,
      '5': 9,
      '10': 'leg2FromCurrency'
    },
    {'1': 'leg_2_to_currency', '3': 24, '4': 1, '5': 9, '10': 'leg2ToCurrency'},
    {'1': 'leg_2_from_amount', '3': 25, '4': 1, '5': 9, '10': 'leg2FromAmount'},
    {'1': 'leg_2_to_amount', '3': 26, '4': 1, '5': 9, '10': 'leg2ToAmount'},
    {
      '1': 'leg_2_quoted_price',
      '3': 27,
      '4': 1,
      '5': 9,
      '10': 'leg2QuotedPrice'
    },
    {'1': 'leg_2_spread_bps', '3': 28, '4': 1, '5': 5, '10': 'leg2SpreadBps'},
  ],
};

/// Descriptor for `CreateSwapQuoteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createSwapQuoteResponseDescriptor = $convert.base64Decode(
    'ChdDcmVhdGVTd2FwUXVvdGVSZXNwb25zZRIlCg50cmFuc2FjdGlvbl9pZBgBIAEoCVINdHJhbn'
    'NhY3Rpb25JZBIcCglyZWZlcmVuY2UYAiABKAlSCXJlZmVyZW5jZRIZCghxdW90ZV9pZBgDIAEo'
    'CVIHcXVvdGVJZBIdCgpleHBpcmVzX2F0GAQgASgJUglleHBpcmVzQXQSIwoNZnJvbV9jdXJyZW'
    '5jeRgFIAEoCVIMZnJvbUN1cnJlbmN5Eh8KC3RvX2N1cnJlbmN5GAYgASgJUgp0b0N1cnJlbmN5'
    'Eh8KC2Zyb21fYW1vdW50GAcgASgJUgpmcm9tQW1vdW50EhsKCXRvX2Ftb3VudBgIIAEoCVIIdG'
    '9BbW91bnQSIQoMcXVvdGVkX3ByaWNlGAkgASgJUgtxdW90ZWRQcmljZRIdCgpzcHJlYWRfYnBz'
    'GAogASgFUglzcHJlYWRCcHMSLAoSc3ByZWFkX21pbm9yX3VuaXRzGAsgASgDUhBzcHJlYWRNaW'
    '5vclVuaXRzEioKEWlzX2lkZW1wb3RlbnRfaGl0GAwgASgIUg9pc0lkZW1wb3RlbnRIaXQSHQoK'
    'cm91dGVfa2luZBgNIAEoCVIJcm91dGVLaW5kEjMKFWludGVybWVkaWF0ZV9jdXJyZW5jeRgOIA'
    'EoCVIUaW50ZXJtZWRpYXRlQ3VycmVuY3kSIwoObGVnXzFfcXVvdGVfaWQYDyABKAlSC2xlZzFR'
    'dW90ZUlkEi0KE2xlZ18xX2Zyb21fY3VycmVuY3kYECABKAlSEGxlZzFGcm9tQ3VycmVuY3kSKQ'
    'oRbGVnXzFfdG9fY3VycmVuY3kYESABKAlSDmxlZzFUb0N1cnJlbmN5EikKEWxlZ18xX2Zyb21f'
    'YW1vdW50GBIgASgJUg5sZWcxRnJvbUFtb3VudBIlCg9sZWdfMV90b19hbW91bnQYEyABKAlSDG'
    'xlZzFUb0Ftb3VudBIrChJsZWdfMV9xdW90ZWRfcHJpY2UYFCABKAlSD2xlZzFRdW90ZWRQcmlj'
    'ZRInChBsZWdfMV9zcHJlYWRfYnBzGBUgASgFUg1sZWcxU3ByZWFkQnBzEiMKDmxlZ18yX3F1b3'
    'RlX2lkGBYgASgJUgtsZWcyUXVvdGVJZBItChNsZWdfMl9mcm9tX2N1cnJlbmN5GBcgASgJUhBs'
    'ZWcyRnJvbUN1cnJlbmN5EikKEWxlZ18yX3RvX2N1cnJlbmN5GBggASgJUg5sZWcyVG9DdXJyZW'
    '5jeRIpChFsZWdfMl9mcm9tX2Ftb3VudBgZIAEoCVIObGVnMkZyb21BbW91bnQSJQoPbGVnXzJf'
    'dG9fYW1vdW50GBogASgJUgxsZWcyVG9BbW91bnQSKwoSbGVnXzJfcXVvdGVkX3ByaWNlGBsgAS'
    'gJUg9sZWcyUXVvdGVkUHJpY2USJwoQbGVnXzJfc3ByZWFkX2JwcxgcIAEoBVINbGVnMlNwcmVh'
    'ZEJwcw==');

@$core.Deprecated('Use refreshSwapQuoteRequestDescriptor instead')
const RefreshSwapQuoteRequest$json = {
  '1': 'RefreshSwapQuoteRequest',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
  ],
};

/// Descriptor for `RefreshSwapQuoteRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List refreshSwapQuoteRequestDescriptor =
    $convert.base64Decode(
        'ChdSZWZyZXNoU3dhcFF1b3RlUmVxdWVzdBIlCg50cmFuc2FjdGlvbl9pZBgBIAEoCVINdHJhbn'
        'NhY3Rpb25JZA==');

@$core.Deprecated('Use refreshSwapQuoteResponseDescriptor instead')
const RefreshSwapQuoteResponse$json = {
  '1': 'RefreshSwapQuoteResponse',
  '2': [
    {'1': 'quote_id', '3': 1, '4': 1, '5': 9, '10': 'quoteId'},
    {'1': 'expires_at', '3': 2, '4': 1, '5': 9, '10': 'expiresAt'},
    {'1': 'quoted_price', '3': 3, '4': 1, '5': 9, '10': 'quotedPrice'},
    {'1': 'from_amount', '3': 4, '4': 1, '5': 9, '10': 'fromAmount'},
    {'1': 'to_amount', '3': 5, '4': 1, '5': 9, '10': 'toAmount'},
  ],
};

/// Descriptor for `RefreshSwapQuoteResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List refreshSwapQuoteResponseDescriptor = $convert.base64Decode(
    'ChhSZWZyZXNoU3dhcFF1b3RlUmVzcG9uc2USGQoIcXVvdGVfaWQYASABKAlSB3F1b3RlSWQSHQ'
    'oKZXhwaXJlc19hdBgCIAEoCVIJZXhwaXJlc0F0EiEKDHF1b3RlZF9wcmljZRgDIAEoCVILcXVv'
    'dGVkUHJpY2USHwoLZnJvbV9hbW91bnQYBCABKAlSCmZyb21BbW91bnQSGwoJdG9fYW1vdW50GA'
    'UgASgJUgh0b0Ftb3VudA==');

@$core.Deprecated('Use confirmSwapRequestDescriptor instead')
const ConfirmSwapRequest$json = {
  '1': 'ConfirmSwapRequest',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
  ],
};

/// Descriptor for `ConfirmSwapRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmSwapRequestDescriptor = $convert.base64Decode(
    'ChJDb25maXJtU3dhcFJlcXVlc3QSJQoOdHJhbnNhY3Rpb25faWQYASABKAlSDXRyYW5zYWN0aW'
    '9uSWQ=');

@$core.Deprecated('Use confirmSwapResponseDescriptor instead')
const ConfirmSwapResponse$json = {
  '1': 'ConfirmSwapResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
    {'1': 'quidax_swap_id', '3': 3, '4': 1, '5': 9, '10': 'quidaxSwapId'},
    {'1': 'received_amount', '3': 4, '4': 1, '5': 9, '10': 'receivedAmount'},
    {'1': 'execution_price', '3': 5, '4': 1, '5': 9, '10': 'executionPrice'},
    {'1': 'route_kind', '3': 6, '4': 1, '5': 9, '10': 'routeKind'},
    {
      '1': 'leg_1_quidax_swap_id',
      '3': 7,
      '4': 1,
      '5': 9,
      '10': 'leg1QuidaxSwapId'
    },
    {
      '1': 'leg_2_quidax_swap_id',
      '3': 8,
      '4': 1,
      '5': 9,
      '10': 'leg2QuidaxSwapId'
    },
  ],
};

/// Descriptor for `ConfirmSwapResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List confirmSwapResponseDescriptor = $convert.base64Decode(
    'ChNDb25maXJtU3dhcFJlc3BvbnNlEiUKDnRyYW5zYWN0aW9uX2lkGAEgASgJUg10cmFuc2FjdG'
    'lvbklkEhYKBnN0YXR1cxgCIAEoCVIGc3RhdHVzEiQKDnF1aWRheF9zd2FwX2lkGAMgASgJUgxx'
    'dWlkYXhTd2FwSWQSJwoPcmVjZWl2ZWRfYW1vdW50GAQgASgJUg5yZWNlaXZlZEFtb3VudBInCg'
    '9leGVjdXRpb25fcHJpY2UYBSABKAlSDmV4ZWN1dGlvblByaWNlEh0KCnJvdXRlX2tpbmQYBiAB'
    'KAlSCXJvdXRlS2luZBIuChRsZWdfMV9xdWlkYXhfc3dhcF9pZBgHIAEoCVIQbGVnMVF1aWRheF'
    'N3YXBJZBIuChRsZWdfMl9xdWlkYXhfc3dhcF9pZBgIIAEoCVIQbGVnMlF1aWRheFN3YXBJZA==');

@$core.Deprecated('Use getSwapStatusRequestDescriptor instead')
const GetSwapStatusRequest$json = {
  '1': 'GetSwapStatusRequest',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
  ],
};

/// Descriptor for `GetSwapStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSwapStatusRequestDescriptor = $convert.base64Decode(
    'ChRHZXRTd2FwU3RhdHVzUmVxdWVzdBIlCg50cmFuc2FjdGlvbl9pZBgBIAEoCVINdHJhbnNhY3'
    'Rpb25JZA==');

@$core.Deprecated('Use getSwapStatusResponseDescriptor instead')
const GetSwapStatusResponse$json = {
  '1': 'GetSwapStatusResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'reference', '3': 2, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
    {'1': 'from_currency', '3': 4, '4': 1, '5': 9, '10': 'fromCurrency'},
    {'1': 'to_currency', '3': 5, '4': 1, '5': 9, '10': 'toCurrency'},
    {'1': 'from_amount', '3': 6, '4': 1, '5': 9, '10': 'fromAmount'},
    {'1': 'to_amount', '3': 7, '4': 1, '5': 9, '10': 'toAmount'},
    {'1': 'received_amount', '3': 8, '4': 1, '5': 9, '10': 'receivedAmount'},
    {'1': 'execution_price', '3': 9, '4': 1, '5': 9, '10': 'executionPrice'},
    {'1': 'spread_bps', '3': 10, '4': 1, '5': 5, '10': 'spreadBps'},
    {
      '1': 'spread_minor_units',
      '3': 11,
      '4': 1,
      '5': 3,
      '10': 'spreadMinorUnits'
    },
    {'1': 'quidax_swap_id', '3': 12, '4': 1, '5': 9, '10': 'quidaxSwapId'},
    {'1': 'last_error', '3': 13, '4': 1, '5': 9, '10': 'lastError'},
    {'1': 'created_at', '3': 14, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'completed_at', '3': 15, '4': 1, '5': 9, '10': 'completedAt'},
    {'1': 'route_kind', '3': 16, '4': 1, '5': 9, '10': 'routeKind'},
    {
      '1': 'leg_1_quidax_swap_id',
      '3': 17,
      '4': 1,
      '5': 9,
      '10': 'leg1QuidaxSwapId'
    },
    {
      '1': 'leg_2_quidax_swap_id',
      '3': 18,
      '4': 1,
      '5': 9,
      '10': 'leg2QuidaxSwapId'
    },
    {'1': 'leg_1_status', '3': 19, '4': 1, '5': 9, '10': 'leg1Status'},
    {'1': 'leg_2_status', '3': 20, '4': 1, '5': 9, '10': 'leg2Status'},
    {
      '1': 'leg_1_received_amount',
      '3': 21,
      '4': 1,
      '5': 9,
      '10': 'leg1ReceivedAmount'
    },
    {
      '1': 'leg_2_received_amount',
      '3': 22,
      '4': 1,
      '5': 9,
      '10': 'leg2ReceivedAmount'
    },
    {
      '1': 'compensation_status',
      '3': 23,
      '4': 1,
      '5': 9,
      '10': 'compensationStatus'
    },
    {
      '1': 'compensation_shortfall_minor',
      '3': 24,
      '4': 1,
      '5': 3,
      '10': 'compensationShortfallMinor'
    },
  ],
};

/// Descriptor for `GetSwapStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSwapStatusResponseDescriptor = $convert.base64Decode(
    'ChVHZXRTd2FwU3RhdHVzUmVzcG9uc2USJQoOdHJhbnNhY3Rpb25faWQYASABKAlSDXRyYW5zYW'
    'N0aW9uSWQSHAoJcmVmZXJlbmNlGAIgASgJUglyZWZlcmVuY2USFgoGc3RhdHVzGAMgASgJUgZz'
    'dGF0dXMSIwoNZnJvbV9jdXJyZW5jeRgEIAEoCVIMZnJvbUN1cnJlbmN5Eh8KC3RvX2N1cnJlbm'
    'N5GAUgASgJUgp0b0N1cnJlbmN5Eh8KC2Zyb21fYW1vdW50GAYgASgJUgpmcm9tQW1vdW50EhsK'
    'CXRvX2Ftb3VudBgHIAEoCVIIdG9BbW91bnQSJwoPcmVjZWl2ZWRfYW1vdW50GAggASgJUg5yZW'
    'NlaXZlZEFtb3VudBInCg9leGVjdXRpb25fcHJpY2UYCSABKAlSDmV4ZWN1dGlvblByaWNlEh0K'
    'CnNwcmVhZF9icHMYCiABKAVSCXNwcmVhZEJwcxIsChJzcHJlYWRfbWlub3JfdW5pdHMYCyABKA'
    'NSEHNwcmVhZE1pbm9yVW5pdHMSJAoOcXVpZGF4X3N3YXBfaWQYDCABKAlSDHF1aWRheFN3YXBJ'
    'ZBIdCgpsYXN0X2Vycm9yGA0gASgJUglsYXN0RXJyb3ISHQoKY3JlYXRlZF9hdBgOIAEoCVIJY3'
    'JlYXRlZEF0EiEKDGNvbXBsZXRlZF9hdBgPIAEoCVILY29tcGxldGVkQXQSHQoKcm91dGVfa2lu'
    'ZBgQIAEoCVIJcm91dGVLaW5kEi4KFGxlZ18xX3F1aWRheF9zd2FwX2lkGBEgASgJUhBsZWcxUX'
    'VpZGF4U3dhcElkEi4KFGxlZ18yX3F1aWRheF9zd2FwX2lkGBIgASgJUhBsZWcyUXVpZGF4U3dh'
    'cElkEiAKDGxlZ18xX3N0YXR1cxgTIAEoCVIKbGVnMVN0YXR1cxIgCgxsZWdfMl9zdGF0dXMYFC'
    'ABKAlSCmxlZzJTdGF0dXMSMQoVbGVnXzFfcmVjZWl2ZWRfYW1vdW50GBUgASgJUhJsZWcxUmVj'
    'ZWl2ZWRBbW91bnQSMQoVbGVnXzJfcmVjZWl2ZWRfYW1vdW50GBYgASgJUhJsZWcyUmVjZWl2ZW'
    'RBbW91bnQSLwoTY29tcGVuc2F0aW9uX3N0YXR1cxgXIAEoCVISY29tcGVuc2F0aW9uU3RhdHVz'
    'EkAKHGNvbXBlbnNhdGlvbl9zaG9ydGZhbGxfbWlub3IYGCABKANSGmNvbXBlbnNhdGlvblNob3'
    'J0ZmFsbE1pbm9y');

@$core.Deprecated('Use markSettlementsPaidResponseDescriptor instead')
const MarkSettlementsPaidResponse$json = {
  '1': 'MarkSettlementsPaidResponse',
  '2': [
    {'1': 'marked_count', '3': 1, '4': 1, '5': 5, '10': 'markedCount'},
    {'1': 'message', '3': 2, '4': 1, '5': 9, '10': 'message'},
  ],
};

/// Descriptor for `MarkSettlementsPaidResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List markSettlementsPaidResponseDescriptor =
    $convert.base64Decode(
        'ChtNYXJrU2V0dGxlbWVudHNQYWlkUmVzcG9uc2USIQoMbWFya2VkX2NvdW50GAEgASgFUgttYX'
        'JrZWRDb3VudBIYCgdtZXNzYWdlGAIgASgJUgdtZXNzYWdl');

@$core.Deprecated('Use getCryptoConfigRequestDescriptor instead')
const GetCryptoConfigRequest$json = {
  '1': 'GetCryptoConfigRequest',
};

/// Descriptor for `GetCryptoConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoConfigRequestDescriptor =
    $convert.base64Decode('ChZHZXRDcnlwdG9Db25maWdSZXF1ZXN0');

@$core.Deprecated('Use getCryptoConfigResponseDescriptor instead')
const GetCryptoConfigResponse$json = {
  '1': 'GetCryptoConfigResponse',
  '2': [
    {
      '1': 'min_order_minor_units',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.GetCryptoConfigResponse.MinOrderMinorUnitsEntry',
      '10': 'minOrderMinorUnits'
    },
    {
      '1': 'currency_decimals',
      '3': 2,
      '4': 3,
      '5': 11,
      '6': '.pb.GetCryptoConfigResponse.CurrencyDecimalsEntry',
      '10': 'currencyDecimals'
    },
    {
      '1': 'quick_amounts_csv',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pb.GetCryptoConfigResponse.QuickAmountsCsvEntry',
      '10': 'quickAmountsCsv'
    },
    {
      '1': 'default_spread_bps',
      '3': 4,
      '4': 1,
      '5': 5,
      '10': 'defaultSpreadBps'
    },
    {
      '1': 'quote_expiry_seconds',
      '3': 5,
      '4': 1,
      '5': 5,
      '10': 'quoteExpirySeconds'
    },
    {
      '1': 'refresh_grace_seconds',
      '3': 6,
      '4': 1,
      '5': 5,
      '10': 'refreshGraceSeconds'
    },
    {
      '1': 'supported_quote_currencies',
      '3': 7,
      '4': 3,
      '5': 9,
      '10': 'supportedQuoteCurrencies'
    },
    {
      '1': 'fee_display_fallback_bps',
      '3': 8,
      '4': 1,
      '5': 5,
      '10': 'feeDisplayFallbackBps'
    },
    {
      '1': 'op_fee',
      '3': 9,
      '4': 3,
      '5': 11,
      '6': '.pb.GetCryptoConfigResponse.OpFeeEntry',
      '10': 'opFee'
    },
    {
      '1': 'min_deliverable_amounts',
      '3': 10,
      '4': 3,
      '5': 11,
      '6': '.pb.GetCryptoConfigResponse.MinDeliverableAmountsEntry',
      '10': 'minDeliverableAmounts'
    },
  ],
  '3': [
    GetCryptoConfigResponse_MinOrderMinorUnitsEntry$json,
    GetCryptoConfigResponse_CurrencyDecimalsEntry$json,
    GetCryptoConfigResponse_QuickAmountsCsvEntry$json,
    GetCryptoConfigResponse_OpFeeEntry$json,
    GetCryptoConfigResponse_MinDeliverableAmountsEntry$json
  ],
};

@$core.Deprecated('Use getCryptoConfigResponseDescriptor instead')
const GetCryptoConfigResponse_MinOrderMinorUnitsEntry$json = {
  '1': 'MinOrderMinorUnitsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 3, '10': 'value'},
  ],
  '7': {'7': true},
};

@$core.Deprecated('Use getCryptoConfigResponseDescriptor instead')
const GetCryptoConfigResponse_CurrencyDecimalsEntry$json = {
  '1': 'CurrencyDecimalsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 5, '10': 'value'},
  ],
  '7': {'7': true},
};

@$core.Deprecated('Use getCryptoConfigResponseDescriptor instead')
const GetCryptoConfigResponse_QuickAmountsCsvEntry$json = {
  '1': 'QuickAmountsCsvEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

@$core.Deprecated('Use getCryptoConfigResponseDescriptor instead')
const GetCryptoConfigResponse_OpFeeEntry$json = {
  '1': 'OpFeeEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

@$core.Deprecated('Use getCryptoConfigResponseDescriptor instead')
const GetCryptoConfigResponse_MinDeliverableAmountsEntry$json = {
  '1': 'MinDeliverableAmountsEntry',
  '2': [
    {'1': 'key', '3': 1, '4': 1, '5': 9, '10': 'key'},
    {'1': 'value', '3': 2, '4': 1, '5': 9, '10': 'value'},
  ],
  '7': {'7': true},
};

/// Descriptor for `GetCryptoConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoConfigResponseDescriptor = $convert.base64Decode(
    'ChdHZXRDcnlwdG9Db25maWdSZXNwb25zZRJmChVtaW5fb3JkZXJfbWlub3JfdW5pdHMYASADKA'
    'syMy5wYi5HZXRDcnlwdG9Db25maWdSZXNwb25zZS5NaW5PcmRlck1pbm9yVW5pdHNFbnRyeVIS'
    'bWluT3JkZXJNaW5vclVuaXRzEl4KEWN1cnJlbmN5X2RlY2ltYWxzGAIgAygLMjEucGIuR2V0Q3'
    'J5cHRvQ29uZmlnUmVzcG9uc2UuQ3VycmVuY3lEZWNpbWFsc0VudHJ5UhBjdXJyZW5jeURlY2lt'
    'YWxzElwKEXF1aWNrX2Ftb3VudHNfY3N2GAMgAygLMjAucGIuR2V0Q3J5cHRvQ29uZmlnUmVzcG'
    '9uc2UuUXVpY2tBbW91bnRzQ3N2RW50cnlSD3F1aWNrQW1vdW50c0NzdhIsChJkZWZhdWx0X3Nw'
    'cmVhZF9icHMYBCABKAVSEGRlZmF1bHRTcHJlYWRCcHMSMAoUcXVvdGVfZXhwaXJ5X3NlY29uZH'
    'MYBSABKAVSEnF1b3RlRXhwaXJ5U2Vjb25kcxIyChVyZWZyZXNoX2dyYWNlX3NlY29uZHMYBiAB'
    'KAVSE3JlZnJlc2hHcmFjZVNlY29uZHMSPAoac3VwcG9ydGVkX3F1b3RlX2N1cnJlbmNpZXMYBy'
    'ADKAlSGHN1cHBvcnRlZFF1b3RlQ3VycmVuY2llcxI3ChhmZWVfZGlzcGxheV9mYWxsYmFja19i'
    'cHMYCCABKAVSFWZlZURpc3BsYXlGYWxsYmFja0JwcxI9CgZvcF9mZWUYCSADKAsyJi5wYi5HZX'
    'RDcnlwdG9Db25maWdSZXNwb25zZS5PcEZlZUVudHJ5UgVvcEZlZRJuChdtaW5fZGVsaXZlcmFi'
    'bGVfYW1vdW50cxgKIAMoCzI2LnBiLkdldENyeXB0b0NvbmZpZ1Jlc3BvbnNlLk1pbkRlbGl2ZX'
    'JhYmxlQW1vdW50c0VudHJ5UhVtaW5EZWxpdmVyYWJsZUFtb3VudHMaRQoXTWluT3JkZXJNaW5v'
    'clVuaXRzRW50cnkSEAoDa2V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiABKANSBXZhbHVlOgI4AR'
    'pDChVDdXJyZW5jeURlY2ltYWxzRW50cnkSEAoDa2V5GAEgASgJUgNrZXkSFAoFdmFsdWUYAiAB'
    'KAVSBXZhbHVlOgI4ARpCChRRdWlja0Ftb3VudHNDc3ZFbnRyeRIQCgNrZXkYASABKAlSA2tleR'
    'IUCgV2YWx1ZRgCIAEoCVIFdmFsdWU6AjgBGjgKCk9wRmVlRW50cnkSEAoDa2V5GAEgASgJUgNr'
    'ZXkSFAoFdmFsdWUYAiABKAlSBXZhbHVlOgI4ARpIChpNaW5EZWxpdmVyYWJsZUFtb3VudHNFbn'
    'RyeRIQCgNrZXkYASABKAlSA2tleRIUCgV2YWx1ZRgCIAEoCVIFdmFsdWU6AjgB');

@$core.Deprecated('Use withdrawRequestDescriptor instead')
const WithdrawRequest$json = {
  '1': 'WithdrawRequest',
  '2': [
    {'1': 'account_id', '3': 1, '4': 1, '5': 9, '10': 'accountId'},
    {'1': 'recipient_type', '3': 2, '4': 1, '5': 9, '10': 'recipientType'},
    {'1': 'currency', '3': 3, '4': 1, '5': 9, '10': 'currency'},
    {
      '1': 'amount_minor_units',
      '3': 4,
      '4': 1,
      '5': 3,
      '10': 'amountMinorUnits'
    },
    {'1': 'fund_uid', '3': 5, '4': 1, '5': 9, '10': 'fundUid'},
    {'1': 'network', '3': 6, '4': 1, '5': 9, '10': 'network'},
    {'1': 'destination_tag', '3': 7, '4': 1, '5': 9, '10': 'destinationTag'},
    {'1': 'transaction_note', '3': 8, '4': 1, '5': 9, '10': 'transactionNote'},
    {'1': 'narration', '3': 9, '4': 1, '5': 9, '10': 'narration'},
    {'1': 'client_intent_id', '3': 10, '4': 1, '5': 9, '10': 'clientIntentId'},
    {'1': 'transaction_pin', '3': 11, '4': 1, '5': 9, '10': 'transactionPin'},
    {
      '1': 'recipient_user_id',
      '3': 12,
      '4': 1,
      '5': 9,
      '10': 'recipientUserId'
    },
    {
      '1': 'recipient_username',
      '3': 13,
      '4': 1,
      '5': 9,
      '10': 'recipientUsername'
    },
    {'1': 'auto_fund', '3': 14, '4': 1, '5': 8, '10': 'autoFund'},
  ],
};

/// Descriptor for `WithdrawRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List withdrawRequestDescriptor = $convert.base64Decode(
    'Cg9XaXRoZHJhd1JlcXVlc3QSHQoKYWNjb3VudF9pZBgBIAEoCVIJYWNjb3VudElkEiUKDnJlY2'
    'lwaWVudF90eXBlGAIgASgJUg1yZWNpcGllbnRUeXBlEhoKCGN1cnJlbmN5GAMgASgJUghjdXJy'
    'ZW5jeRIsChJhbW91bnRfbWlub3JfdW5pdHMYBCABKANSEGFtb3VudE1pbm9yVW5pdHMSGQoIZn'
    'VuZF91aWQYBSABKAlSB2Z1bmRVaWQSGAoHbmV0d29yaxgGIAEoCVIHbmV0d29yaxInCg9kZXN0'
    'aW5hdGlvbl90YWcYByABKAlSDmRlc3RpbmF0aW9uVGFnEikKEHRyYW5zYWN0aW9uX25vdGUYCC'
    'ABKAlSD3RyYW5zYWN0aW9uTm90ZRIcCgluYXJyYXRpb24YCSABKAlSCW5hcnJhdGlvbhIoChBj'
    'bGllbnRfaW50ZW50X2lkGAogASgJUg5jbGllbnRJbnRlbnRJZBInCg90cmFuc2FjdGlvbl9waW'
    '4YCyABKAlSDnRyYW5zYWN0aW9uUGluEioKEXJlY2lwaWVudF91c2VyX2lkGAwgASgJUg9yZWNp'
    'cGllbnRVc2VySWQSLQoScmVjaXBpZW50X3VzZXJuYW1lGA0gASgJUhFyZWNpcGllbnRVc2Vybm'
    'FtZRIbCglhdXRvX2Z1bmQYDiABKAhSCGF1dG9GdW5k');

@$core.Deprecated('Use withdrawResponseDescriptor instead')
const WithdrawResponse$json = {
  '1': 'WithdrawResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'reference', '3': 2, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'quidax_withdraw_id',
      '3': 4,
      '4': 1,
      '5': 9,
      '10': 'quidaxWithdrawId'
    },
    {'1': 'is_idempotent_hit', '3': 5, '4': 1, '5': 8, '10': 'isIdempotentHit'},
  ],
};

/// Descriptor for `WithdrawResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List withdrawResponseDescriptor = $convert.base64Decode(
    'ChBXaXRoZHJhd1Jlc3BvbnNlEiUKDnRyYW5zYWN0aW9uX2lkGAEgASgJUg10cmFuc2FjdGlvbk'
    'lkEhwKCXJlZmVyZW5jZRgCIAEoCVIJcmVmZXJlbmNlEhYKBnN0YXR1cxgDIAEoCVIGc3RhdHVz'
    'EiwKEnF1aWRheF93aXRoZHJhd19pZBgEIAEoCVIQcXVpZGF4V2l0aGRyYXdJZBIqChFpc19pZG'
    'VtcG90ZW50X2hpdBgFIAEoCFIPaXNJZGVtcG90ZW50SGl0');

@$core.Deprecated('Use getCryptoWithdrawalStatusRequestDescriptor instead')
const GetCryptoWithdrawalStatusRequest$json = {
  '1': 'GetCryptoWithdrawalStatusRequest',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'reference', '3': 2, '4': 1, '5': 9, '10': 'reference'},
  ],
};

/// Descriptor for `GetCryptoWithdrawalStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoWithdrawalStatusRequestDescriptor =
    $convert.base64Decode(
        'CiBHZXRDcnlwdG9XaXRoZHJhd2FsU3RhdHVzUmVxdWVzdBIlCg50cmFuc2FjdGlvbl9pZBgBIA'
        'EoCVINdHJhbnNhY3Rpb25JZBIcCglyZWZlcmVuY2UYAiABKAlSCXJlZmVyZW5jZQ==');

@$core.Deprecated('Use getCryptoWithdrawalStatusResponseDescriptor instead')
const GetCryptoWithdrawalStatusResponse$json = {
  '1': 'GetCryptoWithdrawalStatusResponse',
  '2': [
    {'1': 'transaction_id', '3': 1, '4': 1, '5': 9, '10': 'transactionId'},
    {'1': 'reference', '3': 2, '4': 1, '5': 9, '10': 'reference'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
    {'1': 'currency', '3': 4, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'amount_decimal', '3': 5, '4': 1, '5': 9, '10': 'amountDecimal'},
    {'1': 'fee_decimal', '3': 6, '4': 1, '5': 9, '10': 'feeDecimal'},
    {'1': 'total_decimal', '3': 7, '4': 1, '5': 9, '10': 'totalDecimal'},
    {'1': 'recipient_type', '3': 8, '4': 1, '5': 9, '10': 'recipientType'},
    {'1': 'fund_uid', '3': 9, '4': 1, '5': 9, '10': 'fundUid'},
    {'1': 'network', '3': 10, '4': 1, '5': 9, '10': 'network'},
    {'1': 'txid', '3': 11, '4': 1, '5': 9, '10': 'txid'},
    {
      '1': 'quidax_withdraw_id',
      '3': 12,
      '4': 1,
      '5': 9,
      '10': 'quidaxWithdrawId'
    },
    {'1': 'fail_reason', '3': 13, '4': 1, '5': 9, '10': 'failReason'},
    {'1': 'created_at', '3': 14, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'done_at', '3': 15, '4': 1, '5': 9, '10': 'doneAt'},
    {'1': 'transaction_note', '3': 16, '4': 1, '5': 9, '10': 'transactionNote'},
    {'1': 'narration', '3': 17, '4': 1, '5': 9, '10': 'narration'},
    {
      '1': 'recipient_user_id',
      '3': 18,
      '4': 1,
      '5': 9,
      '10': 'recipientUserId'
    },
    {
      '1': 'recipient_username',
      '3': 19,
      '4': 1,
      '5': 9,
      '10': 'recipientUsername'
    },
    {'1': 'sender_user_id', '3': 20, '4': 1, '5': 9, '10': 'senderUserId'},
    {'1': 'is_send_autobuy', '3': 21, '4': 1, '5': 8, '10': 'isSendAutobuy'},
    {'1': 'sab_sub_status', '3': 22, '4': 1, '5': 9, '10': 'sabSubStatus'},
    {'1': 'fiat_currency', '3': 23, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {
      '1': 'fiat_reserved_minor',
      '3': 24,
      '4': 1,
      '5': 3,
      '10': 'fiatReservedMinor'
    },
    {'1': 'buy_cost_minor', '3': 25, '4': 1, '5': 3, '10': 'buyCostMinor'},
    {'1': 'margin_minor', '3': 26, '4': 1, '5': 3, '10': 'marginMinor'},
    {'1': 'bought_minor', '3': 27, '4': 1, '5': 3, '10': 'boughtMinor'},
    {
      '1': 'held_from_balance_minor',
      '3': 28,
      '4': 1,
      '5': 3,
      '10': 'heldFromBalanceMinor'
    },
    {'1': 'buy_rate_decimal', '3': 29, '4': 1, '5': 9, '10': 'buyRateDecimal'},
  ],
};

/// Descriptor for `GetCryptoWithdrawalStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoWithdrawalStatusResponseDescriptor = $convert.base64Decode(
    'CiFHZXRDcnlwdG9XaXRoZHJhd2FsU3RhdHVzUmVzcG9uc2USJQoOdHJhbnNhY3Rpb25faWQYAS'
    'ABKAlSDXRyYW5zYWN0aW9uSWQSHAoJcmVmZXJlbmNlGAIgASgJUglyZWZlcmVuY2USFgoGc3Rh'
    'dHVzGAMgASgJUgZzdGF0dXMSGgoIY3VycmVuY3kYBCABKAlSCGN1cnJlbmN5EiUKDmFtb3VudF'
    '9kZWNpbWFsGAUgASgJUg1hbW91bnREZWNpbWFsEh8KC2ZlZV9kZWNpbWFsGAYgASgJUgpmZWVE'
    'ZWNpbWFsEiMKDXRvdGFsX2RlY2ltYWwYByABKAlSDHRvdGFsRGVjaW1hbBIlCg5yZWNpcGllbn'
    'RfdHlwZRgIIAEoCVINcmVjaXBpZW50VHlwZRIZCghmdW5kX3VpZBgJIAEoCVIHZnVuZFVpZBIY'
    'CgduZXR3b3JrGAogASgJUgduZXR3b3JrEhIKBHR4aWQYCyABKAlSBHR4aWQSLAoScXVpZGF4X3'
    'dpdGhkcmF3X2lkGAwgASgJUhBxdWlkYXhXaXRoZHJhd0lkEh8KC2ZhaWxfcmVhc29uGA0gASgJ'
    'UgpmYWlsUmVhc29uEh0KCmNyZWF0ZWRfYXQYDiABKAlSCWNyZWF0ZWRBdBIXCgdkb25lX2F0GA'
    '8gASgJUgZkb25lQXQSKQoQdHJhbnNhY3Rpb25fbm90ZRgQIAEoCVIPdHJhbnNhY3Rpb25Ob3Rl'
    'EhwKCW5hcnJhdGlvbhgRIAEoCVIJbmFycmF0aW9uEioKEXJlY2lwaWVudF91c2VyX2lkGBIgAS'
    'gJUg9yZWNpcGllbnRVc2VySWQSLQoScmVjaXBpZW50X3VzZXJuYW1lGBMgASgJUhFyZWNpcGll'
    'bnRVc2VybmFtZRIkCg5zZW5kZXJfdXNlcl9pZBgUIAEoCVIMc2VuZGVyVXNlcklkEiYKD2lzX3'
    'NlbmRfYXV0b2J1eRgVIAEoCFINaXNTZW5kQXV0b2J1eRIkCg5zYWJfc3ViX3N0YXR1cxgWIAEo'
    'CVIMc2FiU3ViU3RhdHVzEiMKDWZpYXRfY3VycmVuY3kYFyABKAlSDGZpYXRDdXJyZW5jeRIuCh'
    'NmaWF0X3Jlc2VydmVkX21pbm9yGBggASgDUhFmaWF0UmVzZXJ2ZWRNaW5vchIkCg5idXlfY29z'
    'dF9taW5vchgZIAEoA1IMYnV5Q29zdE1pbm9yEiEKDG1hcmdpbl9taW5vchgaIAEoA1ILbWFyZ2'
    'luTWlub3ISIQoMYm91Z2h0X21pbm9yGBsgASgDUgtib3VnaHRNaW5vchI1ChdoZWxkX2Zyb21f'
    'YmFsYW5jZV9taW5vchgcIAEoA1IUaGVsZEZyb21CYWxhbmNlTWlub3ISKAoQYnV5X3JhdGVfZG'
    'VjaW1hbBgdIAEoCVIOYnV5UmF0ZURlY2ltYWw=');

@$core.Deprecated('Use getUserCryptoWithdrawalsRequestDescriptor instead')
const GetUserCryptoWithdrawalsRequest$json = {
  '1': 'GetUserCryptoWithdrawalsRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 2, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
    {'1': 'currency', '3': 4, '4': 1, '5': 9, '10': 'currency'},
  ],
};

/// Descriptor for `GetUserCryptoWithdrawalsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserCryptoWithdrawalsRequestDescriptor =
    $convert.base64Decode(
        'Ch9HZXRVc2VyQ3J5cHRvV2l0aGRyYXdhbHNSZXF1ZXN0EhIKBHBhZ2UYASABKAVSBHBhZ2USGQ'
        'oIcGVyX3BhZ2UYAiABKAVSB3BlclBhZ2USFgoGc3RhdHVzGAMgASgJUgZzdGF0dXMSGgoIY3Vy'
        'cmVuY3kYBCABKAlSCGN1cnJlbmN5');

@$core.Deprecated('Use getUserCryptoWithdrawalsResponseDescriptor instead')
const GetUserCryptoWithdrawalsResponse$json = {
  '1': 'GetUserCryptoWithdrawalsResponse',
  '2': [
    {
      '1': 'withdrawals',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.GetCryptoWithdrawalStatusResponse',
      '10': 'withdrawals'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 3, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `GetUserCryptoWithdrawalsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserCryptoWithdrawalsResponseDescriptor =
    $convert.base64Decode(
        'CiBHZXRVc2VyQ3J5cHRvV2l0aGRyYXdhbHNSZXNwb25zZRJHCgt3aXRoZHJhd2FscxgBIAMoCz'
        'IlLnBiLkdldENyeXB0b1dpdGhkcmF3YWxTdGF0dXNSZXNwb25zZVILd2l0aGRyYXdhbHMSFAoF'
        'dG90YWwYAiABKANSBXRvdGFsEhIKBHBhZ2UYAyABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYBCABKA'
        'VSB3BlclBhZ2U=');

@$core.Deprecated('Use quidaxAssetNetworkDescriptor instead')
const QuidaxAssetNetwork$json = {
  '1': 'QuidaxAssetNetwork',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 2, '4': 1, '5': 9, '10': 'network'},
    {'1': 'network_name', '3': 3, '4': 1, '5': 9, '10': 'networkName'},
    {'1': 'deposit_enabled', '3': 4, '4': 1, '5': 8, '10': 'depositEnabled'},
    {'1': 'withdraw_enabled', '3': 5, '4': 1, '5': 8, '10': 'withdrawEnabled'},
    {
      '1': 'min_deposit_decimal',
      '3': 6,
      '4': 1,
      '5': 9,
      '10': 'minDepositDecimal'
    },
    {
      '1': 'min_deposit_minor_units',
      '3': 7,
      '4': 1,
      '5': 3,
      '10': 'minDepositMinorUnits'
    },
    {
      '1': 'withdraw_fee_decimal',
      '3': 8,
      '4': 1,
      '5': 9,
      '10': 'withdrawFeeDecimal'
    },
    {
      '1': 'withdraw_fee_minor_units',
      '3': 9,
      '4': 1,
      '5': 3,
      '10': 'withdrawFeeMinorUnits'
    },
    {'1': 'is_default', '3': 10, '4': 1, '5': 8, '10': 'isDefault'},
    {'1': 'notes', '3': 11, '4': 1, '5': 9, '10': 'notes'},
    {
      '1': 'min_withdraw_decimal',
      '3': 12,
      '4': 1,
      '5': 9,
      '10': 'minWithdrawDecimal'
    },
  ],
};

/// Descriptor for `QuidaxAssetNetwork`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List quidaxAssetNetworkDescriptor = $convert.base64Decode(
    'ChJRdWlkYXhBc3NldE5ldHdvcmsSGgoIY3VycmVuY3kYASABKAlSCGN1cnJlbmN5EhgKB25ldH'
    'dvcmsYAiABKAlSB25ldHdvcmsSIQoMbmV0d29ya19uYW1lGAMgASgJUgtuZXR3b3JrTmFtZRIn'
    'Cg9kZXBvc2l0X2VuYWJsZWQYBCABKAhSDmRlcG9zaXRFbmFibGVkEikKEHdpdGhkcmF3X2VuYW'
    'JsZWQYBSABKAhSD3dpdGhkcmF3RW5hYmxlZBIuChNtaW5fZGVwb3NpdF9kZWNpbWFsGAYgASgJ'
    'UhFtaW5EZXBvc2l0RGVjaW1hbBI1ChdtaW5fZGVwb3NpdF9taW5vcl91bml0cxgHIAEoA1IUbW'
    'luRGVwb3NpdE1pbm9yVW5pdHMSMAoUd2l0aGRyYXdfZmVlX2RlY2ltYWwYCCABKAlSEndpdGhk'
    'cmF3RmVlRGVjaW1hbBI3Chh3aXRoZHJhd19mZWVfbWlub3JfdW5pdHMYCSABKANSFXdpdGhkcm'
    'F3RmVlTWlub3JVbml0cxIdCgppc19kZWZhdWx0GAogASgIUglpc0RlZmF1bHQSFAoFbm90ZXMY'
    'CyABKAlSBW5vdGVzEjAKFG1pbl93aXRoZHJhd19kZWNpbWFsGAwgASgJUhJtaW5XaXRoZHJhd0'
    'RlY2ltYWw=');

@$core.Deprecated('Use getSupportedAssetNetworksRequestDescriptor instead')
const GetSupportedAssetNetworksRequest$json = {
  '1': 'GetSupportedAssetNetworksRequest',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
  ],
};

/// Descriptor for `GetSupportedAssetNetworksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSupportedAssetNetworksRequestDescriptor =
    $convert.base64Decode(
        'CiBHZXRTdXBwb3J0ZWRBc3NldE5ldHdvcmtzUmVxdWVzdBIaCghjdXJyZW5jeRgBIAEoCVIIY3'
        'VycmVuY3k=');

@$core.Deprecated('Use getSupportedAssetNetworksResponseDescriptor instead')
const GetSupportedAssetNetworksResponse$json = {
  '1': 'GetSupportedAssetNetworksResponse',
  '2': [
    {
      '1': 'networks',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.QuidaxAssetNetwork',
      '10': 'networks'
    },
  ],
};

/// Descriptor for `GetSupportedAssetNetworksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getSupportedAssetNetworksResponseDescriptor =
    $convert.base64Decode(
        'CiFHZXRTdXBwb3J0ZWRBc3NldE5ldHdvcmtzUmVzcG9uc2USMgoIbmV0d29ya3MYASADKAsyFi'
        '5wYi5RdWlkYXhBc3NldE5ldHdvcmtSCG5ldHdvcmtz');

@$core.Deprecated('Use assetNetworkStatusEntryDescriptor instead')
const AssetNetworkStatusEntry$json = {
  '1': 'AssetNetworkStatusEntry',
  '2': [
    {
      '1': 'network',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.QuidaxAssetNetwork',
      '10': 'network'
    },
    {'1': 'provisioned', '3': 2, '4': 1, '5': 8, '10': 'provisioned'},
    {'1': 'active', '3': 3, '4': 1, '5': 8, '10': 'active'},
  ],
};

/// Descriptor for `AssetNetworkStatusEntry`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List assetNetworkStatusEntryDescriptor = $convert.base64Decode(
    'ChdBc3NldE5ldHdvcmtTdGF0dXNFbnRyeRIwCgduZXR3b3JrGAEgASgLMhYucGIuUXVpZGF4QX'
    'NzZXROZXR3b3JrUgduZXR3b3JrEiAKC3Byb3Zpc2lvbmVkGAIgASgIUgtwcm92aXNpb25lZBIW'
    'CgZhY3RpdmUYAyABKAhSBmFjdGl2ZQ==');

@$core.Deprecated('Use getAssetNetworkStatusRequestDescriptor instead')
const GetAssetNetworkStatusRequest$json = {
  '1': 'GetAssetNetworkStatusRequest',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
  ],
};

/// Descriptor for `GetAssetNetworkStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAssetNetworkStatusRequestDescriptor =
    $convert.base64Decode(
        'ChxHZXRBc3NldE5ldHdvcmtTdGF0dXNSZXF1ZXN0EhoKCGN1cnJlbmN5GAEgASgJUghjdXJyZW'
        '5jeQ==');

@$core.Deprecated('Use getAssetNetworkStatusResponseDescriptor instead')
const GetAssetNetworkStatusResponse$json = {
  '1': 'GetAssetNetworkStatusResponse',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'held', '3': 2, '4': 1, '5': 8, '10': 'held'},
    {'1': 'active_network', '3': 3, '4': 1, '5': 9, '10': 'activeNetwork'},
    {
      '1': 'networks',
      '3': 4,
      '4': 3,
      '5': 11,
      '6': '.pb.AssetNetworkStatusEntry',
      '10': 'networks'
    },
  ],
};

/// Descriptor for `GetAssetNetworkStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAssetNetworkStatusResponseDescriptor = $convert.base64Decode(
    'Ch1HZXRBc3NldE5ldHdvcmtTdGF0dXNSZXNwb25zZRIaCghjdXJyZW5jeRgBIAEoCVIIY3Vycm'
    'VuY3kSEgoEaGVsZBgCIAEoCFIEaGVsZBIlCg5hY3RpdmVfbmV0d29yaxgDIAEoCVINYWN0aXZl'
    'TmV0d29yaxI3CghuZXR3b3JrcxgEIAMoCzIbLnBiLkFzc2V0TmV0d29ya1N0YXR1c0VudHJ5Ug'
    'huZXR3b3Jrcw==');

@$core.Deprecated('Use getCryptoEligibilityRequestDescriptor instead')
const GetCryptoEligibilityRequest$json = {
  '1': 'GetCryptoEligibilityRequest',
};

/// Descriptor for `GetCryptoEligibilityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoEligibilityRequestDescriptor =
    $convert.base64Decode('ChtHZXRDcnlwdG9FbGlnaWJpbGl0eVJlcXVlc3Q=');

@$core.Deprecated('Use getCryptoEligibilityResponseDescriptor instead')
const GetCryptoEligibilityResponse$json = {
  '1': 'GetCryptoEligibilityResponse',
  '2': [
    {'1': 'can_use_crypto', '3': 1, '4': 1, '5': 8, '10': 'canUseCrypto'},
    {'1': 'can_create_wallet', '3': 2, '4': 1, '5': 8, '10': 'canCreateWallet'},
    {'1': 'can_trade', '3': 3, '4': 1, '5': 8, '10': 'canTrade'},
    {'1': 'can_withdraw', '3': 4, '4': 1, '5': 8, '10': 'canWithdraw'},
    {'1': 'current_tier', '3': 5, '4': 1, '5': 5, '10': 'currentTier'},
    {'1': 'required_tier', '3': 6, '4': 1, '5': 5, '10': 'requiredTier'},
    {'1': 'kyc_status', '3': 7, '4': 1, '5': 9, '10': 'kycStatus'},
    {'1': 'reason', '3': 8, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `GetCryptoEligibilityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getCryptoEligibilityResponseDescriptor = $convert.base64Decode(
    'ChxHZXRDcnlwdG9FbGlnaWJpbGl0eVJlc3BvbnNlEiQKDmNhbl91c2VfY3J5cHRvGAEgASgIUg'
    'xjYW5Vc2VDcnlwdG8SKgoRY2FuX2NyZWF0ZV93YWxsZXQYAiABKAhSD2NhbkNyZWF0ZVdhbGxl'
    'dBIbCgljYW5fdHJhZGUYAyABKAhSCGNhblRyYWRlEiEKDGNhbl93aXRoZHJhdxgEIAEoCFILY2'
    'FuV2l0aGRyYXcSIQoMY3VycmVudF90aWVyGAUgASgFUgtjdXJyZW50VGllchIjCg1yZXF1aXJl'
    'ZF90aWVyGAYgASgFUgxyZXF1aXJlZFRpZXISHQoKa3ljX3N0YXR1cxgHIAEoCVIJa3ljU3RhdH'
    'VzEhYKBnJlYXNvbhgIIAEoCVIGcmVhc29u');

@$core.Deprecated('Use ensureWalletAddressRequestDescriptor instead')
const EnsureWalletAddressRequest$json = {
  '1': 'EnsureWalletAddressRequest',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 2, '4': 1, '5': 9, '10': 'network'},
  ],
};

/// Descriptor for `EnsureWalletAddressRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ensureWalletAddressRequestDescriptor =
    $convert.base64Decode(
        'ChpFbnN1cmVXYWxsZXRBZGRyZXNzUmVxdWVzdBIaCghjdXJyZW5jeRgBIAEoCVIIY3VycmVuY3'
        'kSGAoHbmV0d29yaxgCIAEoCVIHbmV0d29yaw==');

@$core.Deprecated('Use ensureWalletAddressResponseDescriptor instead')
const EnsureWalletAddressResponse$json = {
  '1': 'EnsureWalletAddressResponse',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 2, '4': 1, '5': 9, '10': 'network'},
    {'1': 'address', '3': 3, '4': 1, '5': 9, '10': 'address'},
    {'1': 'destination_tag', '3': 4, '4': 1, '5': 9, '10': 'destinationTag'},
    {'1': 'ready', '3': 5, '4': 1, '5': 8, '10': 'ready'},
    {'1': 'creation_status', '3': 6, '4': 1, '5': 9, '10': 'creationStatus'},
  ],
};

/// Descriptor for `EnsureWalletAddressResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List ensureWalletAddressResponseDescriptor = $convert.base64Decode(
    'ChtFbnN1cmVXYWxsZXRBZGRyZXNzUmVzcG9uc2USGgoIY3VycmVuY3kYASABKAlSCGN1cnJlbm'
    'N5EhgKB25ldHdvcmsYAiABKAlSB25ldHdvcmsSGAoHYWRkcmVzcxgDIAEoCVIHYWRkcmVzcxIn'
    'Cg9kZXN0aW5hdGlvbl90YWcYBCABKAlSDmRlc3RpbmF0aW9uVGFnEhQKBXJlYWR5GAUgASgIUg'
    'VyZWFkeRInCg9jcmVhdGlvbl9zdGF0dXMYBiABKAlSDmNyZWF0aW9uU3RhdHVz');

@$core.Deprecated('Use resolveRecipientWalletRequestDescriptor instead')
const ResolveRecipientWalletRequest$json = {
  '1': 'ResolveRecipientWalletRequest',
  '2': [
    {'1': 'recipient_user_id', '3': 1, '4': 1, '5': 9, '10': 'recipientUserId'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 3, '4': 1, '5': 9, '10': 'network'},
  ],
};

/// Descriptor for `ResolveRecipientWalletRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveRecipientWalletRequestDescriptor =
    $convert.base64Decode(
        'Ch1SZXNvbHZlUmVjaXBpZW50V2FsbGV0UmVxdWVzdBIqChFyZWNpcGllbnRfdXNlcl9pZBgBIA'
        'EoCVIPcmVjaXBpZW50VXNlcklkEhoKCGN1cnJlbmN5GAIgASgJUghjdXJyZW5jeRIYCgduZXR3'
        'b3JrGAMgASgJUgduZXR3b3Jr');

@$core.Deprecated('Use resolveRecipientWalletResponseDescriptor instead')
const ResolveRecipientWalletResponse$json = {
  '1': 'ResolveRecipientWalletResponse',
  '2': [
    {'1': 'address', '3': 1, '4': 1, '5': 9, '10': 'address'},
    {'1': 'destination_tag', '3': 2, '4': 1, '5': 9, '10': 'destinationTag'},
    {'1': 'ready', '3': 3, '4': 1, '5': 8, '10': 'ready'},
    {'1': 'creation_status', '3': 4, '4': 1, '5': 9, '10': 'creationStatus'},
  ],
};

/// Descriptor for `ResolveRecipientWalletResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List resolveRecipientWalletResponseDescriptor =
    $convert.base64Decode(
        'Ch5SZXNvbHZlUmVjaXBpZW50V2FsbGV0UmVzcG9uc2USGAoHYWRkcmVzcxgBIAEoCVIHYWRkcm'
        'VzcxInCg9kZXN0aW5hdGlvbl90YWcYAiABKAlSDmRlc3RpbmF0aW9uVGFnEhQKBXJlYWR5GAMg'
        'ASgIUgVyZWFkeRInCg9jcmVhdGlvbl9zdGF0dXMYBCABKAlSDmNyZWF0aW9uU3RhdHVz');

@$core.Deprecated('Use getUserCryptoDepositsRequestDescriptor instead')
const GetUserCryptoDepositsRequest$json = {
  '1': 'GetUserCryptoDepositsRequest',
  '2': [
    {'1': 'page', '3': 1, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 2, '4': 1, '5': 5, '10': 'perPage'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
    {'1': 'currency', '3': 4, '4': 1, '5': 9, '10': 'currency'},
  ],
};

/// Descriptor for `GetUserCryptoDepositsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserCryptoDepositsRequestDescriptor =
    $convert.base64Decode(
        'ChxHZXRVc2VyQ3J5cHRvRGVwb3NpdHNSZXF1ZXN0EhIKBHBhZ2UYASABKAVSBHBhZ2USGQoIcG'
        'VyX3BhZ2UYAiABKAVSB3BlclBhZ2USFgoGc3RhdHVzGAMgASgJUgZzdGF0dXMSGgoIY3VycmVu'
        'Y3kYBCABKAlSCGN1cnJlbmN5');

@$core.Deprecated('Use userCryptoDepositDescriptor instead')
const UserCryptoDeposit$json = {
  '1': 'UserCryptoDeposit',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'type', '3': 2, '4': 1, '5': 9, '10': 'type'},
    {'1': 'currency', '3': 3, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'amount_decimal', '3': 4, '4': 1, '5': 9, '10': 'amountDecimal'},
    {'1': 'status', '3': 5, '4': 1, '5': 9, '10': 'status'},
    {'1': 'txid', '3': 6, '4': 1, '5': 9, '10': 'txid'},
    {'1': 'address', '3': 7, '4': 1, '5': 9, '10': 'address'},
    {'1': 'network', '3': 8, '4': 1, '5': 9, '10': 'network'},
    {'1': 'confirmations', '3': 9, '4': 1, '5': 5, '10': 'confirmations'},
    {
      '1': 'required_confirmations',
      '3': 10,
      '4': 1,
      '5': 5,
      '10': 'requiredConfirmations'
    },
    {'1': 'failure_reason', '3': 11, '4': 1, '5': 9, '10': 'failureReason'},
    {'1': 'created_at', '3': 12, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'done_at', '3': 13, '4': 1, '5': 9, '10': 'doneAt'},
  ],
};

/// Descriptor for `UserCryptoDeposit`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List userCryptoDepositDescriptor = $convert.base64Decode(
    'ChFVc2VyQ3J5cHRvRGVwb3NpdBIOCgJpZBgBIAEoCVICaWQSEgoEdHlwZRgCIAEoCVIEdHlwZR'
    'IaCghjdXJyZW5jeRgDIAEoCVIIY3VycmVuY3kSJQoOYW1vdW50X2RlY2ltYWwYBCABKAlSDWFt'
    'b3VudERlY2ltYWwSFgoGc3RhdHVzGAUgASgJUgZzdGF0dXMSEgoEdHhpZBgGIAEoCVIEdHhpZB'
    'IYCgdhZGRyZXNzGAcgASgJUgdhZGRyZXNzEhgKB25ldHdvcmsYCCABKAlSB25ldHdvcmsSJAoN'
    'Y29uZmlybWF0aW9ucxgJIAEoBVINY29uZmlybWF0aW9ucxI1ChZyZXF1aXJlZF9jb25maXJtYX'
    'Rpb25zGAogASgFUhVyZXF1aXJlZENvbmZpcm1hdGlvbnMSJQoOZmFpbHVyZV9yZWFzb24YCyAB'
    'KAlSDWZhaWx1cmVSZWFzb24SHQoKY3JlYXRlZF9hdBgMIAEoCVIJY3JlYXRlZEF0EhcKB2Rvbm'
    'VfYXQYDSABKAlSBmRvbmVBdA==');

@$core.Deprecated('Use getUserCryptoDepositsResponseDescriptor instead')
const GetUserCryptoDepositsResponse$json = {
  '1': 'GetUserCryptoDepositsResponse',
  '2': [
    {
      '1': 'deposits',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.UserCryptoDeposit',
      '10': 'deposits'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 3, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `GetUserCryptoDepositsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getUserCryptoDepositsResponseDescriptor =
    $convert.base64Decode(
        'Ch1HZXRVc2VyQ3J5cHRvRGVwb3NpdHNSZXNwb25zZRIxCghkZXBvc2l0cxgBIAMoCzIVLnBiLl'
        'VzZXJDcnlwdG9EZXBvc2l0UghkZXBvc2l0cxIUCgV0b3RhbBgCIAEoA1IFdG90YWwSEgoEcGFn'
        'ZRgDIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgEIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use adminListAssetNetworksRequestDescriptor instead')
const AdminListAssetNetworksRequest$json = {
  '1': 'AdminListAssetNetworksRequest',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
  ],
};

/// Descriptor for `AdminListAssetNetworksRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListAssetNetworksRequestDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pbkxpc3RBc3NldE5ldHdvcmtzUmVxdWVzdBIaCghjdXJyZW5jeRgBIAEoCVIIY3Vycm'
        'VuY3k=');

@$core.Deprecated('Use adminListAssetNetworksResponseDescriptor instead')
const AdminListAssetNetworksResponse$json = {
  '1': 'AdminListAssetNetworksResponse',
  '2': [
    {
      '1': 'networks',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.QuidaxAssetNetwork',
      '10': 'networks'
    },
  ],
};

/// Descriptor for `AdminListAssetNetworksResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListAssetNetworksResponseDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pbkxpc3RBc3NldE5ldHdvcmtzUmVzcG9uc2USMgoIbmV0d29ya3MYASADKAsyFi5wYi'
        '5RdWlkYXhBc3NldE5ldHdvcmtSCG5ldHdvcmtz');

@$core.Deprecated('Use adminUpdateAssetNetworkRequestDescriptor instead')
const AdminUpdateAssetNetworkRequest$json = {
  '1': 'AdminUpdateAssetNetworkRequest',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'network', '3': 2, '4': 1, '5': 9, '10': 'network'},
    {
      '1': 'has_deposit_enabled',
      '3': 3,
      '4': 1,
      '5': 8,
      '10': 'hasDepositEnabled'
    },
    {'1': 'deposit_enabled', '3': 4, '4': 1, '5': 8, '10': 'depositEnabled'},
    {
      '1': 'has_withdraw_enabled',
      '3': 5,
      '4': 1,
      '5': 8,
      '10': 'hasWithdrawEnabled'
    },
    {'1': 'withdraw_enabled', '3': 6, '4': 1, '5': 8, '10': 'withdrawEnabled'},
    {'1': 'has_min_deposit', '3': 7, '4': 1, '5': 8, '10': 'hasMinDeposit'},
    {
      '1': 'min_deposit_decimal',
      '3': 8,
      '4': 1,
      '5': 9,
      '10': 'minDepositDecimal'
    },
    {'1': 'has_withdraw_fee', '3': 9, '4': 1, '5': 8, '10': 'hasWithdrawFee'},
    {
      '1': 'withdraw_fee_decimal',
      '3': 10,
      '4': 1,
      '5': 9,
      '10': 'withdrawFeeDecimal'
    },
    {'1': 'has_notes', '3': 11, '4': 1, '5': 8, '10': 'hasNotes'},
    {'1': 'notes', '3': 12, '4': 1, '5': 9, '10': 'notes'},
    {'1': 'has_is_default', '3': 13, '4': 1, '5': 8, '10': 'hasIsDefault'},
    {'1': 'is_default', '3': 14, '4': 1, '5': 8, '10': 'isDefault'},
  ],
};

/// Descriptor for `AdminUpdateAssetNetworkRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminUpdateAssetNetworkRequestDescriptor = $convert.base64Decode(
    'Ch5BZG1pblVwZGF0ZUFzc2V0TmV0d29ya1JlcXVlc3QSGgoIY3VycmVuY3kYASABKAlSCGN1cn'
    'JlbmN5EhgKB25ldHdvcmsYAiABKAlSB25ldHdvcmsSLgoTaGFzX2RlcG9zaXRfZW5hYmxlZBgD'
    'IAEoCFIRaGFzRGVwb3NpdEVuYWJsZWQSJwoPZGVwb3NpdF9lbmFibGVkGAQgASgIUg5kZXBvc2'
    'l0RW5hYmxlZBIwChRoYXNfd2l0aGRyYXdfZW5hYmxlZBgFIAEoCFISaGFzV2l0aGRyYXdFbmFi'
    'bGVkEikKEHdpdGhkcmF3X2VuYWJsZWQYBiABKAhSD3dpdGhkcmF3RW5hYmxlZBImCg9oYXNfbW'
    'luX2RlcG9zaXQYByABKAhSDWhhc01pbkRlcG9zaXQSLgoTbWluX2RlcG9zaXRfZGVjaW1hbBgI'
    'IAEoCVIRbWluRGVwb3NpdERlY2ltYWwSKAoQaGFzX3dpdGhkcmF3X2ZlZRgJIAEoCFIOaGFzV2'
    'l0aGRyYXdGZWUSMAoUd2l0aGRyYXdfZmVlX2RlY2ltYWwYCiABKAlSEndpdGhkcmF3RmVlRGVj'
    'aW1hbBIbCgloYXNfbm90ZXMYCyABKAhSCGhhc05vdGVzEhQKBW5vdGVzGAwgASgJUgVub3Rlcx'
    'IkCg5oYXNfaXNfZGVmYXVsdBgNIAEoCFIMaGFzSXNEZWZhdWx0Eh0KCmlzX2RlZmF1bHQYDiAB'
    'KAhSCWlzRGVmYXVsdA==');

@$core.Deprecated('Use adminUpdateAssetNetworkResponseDescriptor instead')
const AdminUpdateAssetNetworkResponse$json = {
  '1': 'AdminUpdateAssetNetworkResponse',
  '2': [
    {
      '1': 'network',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.QuidaxAssetNetwork',
      '10': 'network'
    },
  ],
};

/// Descriptor for `AdminUpdateAssetNetworkResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminUpdateAssetNetworkResponseDescriptor =
    $convert.base64Decode(
        'Ch9BZG1pblVwZGF0ZUFzc2V0TmV0d29ya1Jlc3BvbnNlEjAKB25ldHdvcmsYASABKAsyFi5wYi'
        '5RdWlkYXhBc3NldE5ldHdvcmtSB25ldHdvcms=');

@$core.Deprecated('Use quidaxSupportedMarketDescriptor instead')
const QuidaxSupportedMarket$json = {
  '1': 'QuidaxSupportedMarket',
  '2': [
    {'1': 'market_id', '3': 1, '4': 1, '5': 9, '10': 'marketId'},
    {'1': 'base_currency', '3': 2, '4': 1, '5': 9, '10': 'baseCurrency'},
    {'1': 'quote_currency', '3': 3, '4': 1, '5': 9, '10': 'quoteCurrency'},
    {'1': 'market_name', '3': 4, '4': 1, '5': 9, '10': 'marketName'},
    {'1': 'maker_fee', '3': 5, '4': 1, '5': 1, '10': 'makerFee'},
    {'1': 'taker_fee', '3': 6, '4': 1, '5': 1, '10': 'takerFee'},
    {'1': 'is_active', '3': 7, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'last_synced_at', '3': 8, '4': 1, '5': 9, '10': 'lastSyncedAt'},
    {'1': 'updated_at', '3': 9, '4': 1, '5': 9, '10': 'updatedAt'},
    {'1': 'bridge_enabled', '3': 10, '4': 1, '5': 8, '10': 'bridgeEnabled'},
  ],
};

/// Descriptor for `QuidaxSupportedMarket`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List quidaxSupportedMarketDescriptor = $convert.base64Decode(
    'ChVRdWlkYXhTdXBwb3J0ZWRNYXJrZXQSGwoJbWFya2V0X2lkGAEgASgJUghtYXJrZXRJZBIjCg'
    '1iYXNlX2N1cnJlbmN5GAIgASgJUgxiYXNlQ3VycmVuY3kSJQoOcXVvdGVfY3VycmVuY3kYAyAB'
    'KAlSDXF1b3RlQ3VycmVuY3kSHwoLbWFya2V0X25hbWUYBCABKAlSCm1hcmtldE5hbWUSGwoJbW'
    'FrZXJfZmVlGAUgASgBUghtYWtlckZlZRIbCgl0YWtlcl9mZWUYBiABKAFSCHRha2VyRmVlEhsK'
    'CWlzX2FjdGl2ZRgHIAEoCFIIaXNBY3RpdmUSJAoObGFzdF9zeW5jZWRfYXQYCCABKAlSDGxhc3'
    'RTeW5jZWRBdBIdCgp1cGRhdGVkX2F0GAkgASgJUgl1cGRhdGVkQXQSJQoOYnJpZGdlX2VuYWJs'
    'ZWQYCiABKAhSDWJyaWRnZUVuYWJsZWQ=');

@$core.Deprecated('Use adminListSupportedMarketsRequestDescriptor instead')
const AdminListSupportedMarketsRequest$json = {
  '1': 'AdminListSupportedMarketsRequest',
};

/// Descriptor for `AdminListSupportedMarketsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListSupportedMarketsRequestDescriptor =
    $convert.base64Decode('CiBBZG1pbkxpc3RTdXBwb3J0ZWRNYXJrZXRzUmVxdWVzdA==');

@$core.Deprecated('Use adminListSupportedMarketsResponseDescriptor instead')
const AdminListSupportedMarketsResponse$json = {
  '1': 'AdminListSupportedMarketsResponse',
  '2': [
    {
      '1': 'markets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.QuidaxSupportedMarket',
      '10': 'markets'
    },
  ],
};

/// Descriptor for `AdminListSupportedMarketsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListSupportedMarketsResponseDescriptor =
    $convert.base64Decode(
        'CiFBZG1pbkxpc3RTdXBwb3J0ZWRNYXJrZXRzUmVzcG9uc2USMwoHbWFya2V0cxgBIAMoCzIZLn'
        'BiLlF1aWRheFN1cHBvcnRlZE1hcmtldFIHbWFya2V0cw==');

@$core.Deprecated('Use adminUpdateSupportedMarketRequestDescriptor instead')
const AdminUpdateSupportedMarketRequest$json = {
  '1': 'AdminUpdateSupportedMarketRequest',
  '2': [
    {'1': 'market_id', '3': 1, '4': 1, '5': 9, '10': 'marketId'},
    {'1': 'has_is_active', '3': 2, '4': 1, '5': 8, '10': 'hasIsActive'},
    {'1': 'is_active', '3': 3, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'has_maker_fee', '3': 4, '4': 1, '5': 8, '10': 'hasMakerFee'},
    {'1': 'maker_fee', '3': 5, '4': 1, '5': 1, '10': 'makerFee'},
    {'1': 'has_taker_fee', '3': 6, '4': 1, '5': 8, '10': 'hasTakerFee'},
    {'1': 'taker_fee', '3': 7, '4': 1, '5': 1, '10': 'takerFee'},
    {
      '1': 'has_bridge_enabled',
      '3': 8,
      '4': 1,
      '5': 8,
      '10': 'hasBridgeEnabled'
    },
    {'1': 'bridge_enabled', '3': 9, '4': 1, '5': 8, '10': 'bridgeEnabled'},
  ],
};

/// Descriptor for `AdminUpdateSupportedMarketRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminUpdateSupportedMarketRequestDescriptor = $convert.base64Decode(
    'CiFBZG1pblVwZGF0ZVN1cHBvcnRlZE1hcmtldFJlcXVlc3QSGwoJbWFya2V0X2lkGAEgASgJUg'
    'htYXJrZXRJZBIiCg1oYXNfaXNfYWN0aXZlGAIgASgIUgtoYXNJc0FjdGl2ZRIbCglpc19hY3Rp'
    'dmUYAyABKAhSCGlzQWN0aXZlEiIKDWhhc19tYWtlcl9mZWUYBCABKAhSC2hhc01ha2VyRmVlEh'
    'sKCW1ha2VyX2ZlZRgFIAEoAVIIbWFrZXJGZWUSIgoNaGFzX3Rha2VyX2ZlZRgGIAEoCFILaGFz'
    'VGFrZXJGZWUSGwoJdGFrZXJfZmVlGAcgASgBUgh0YWtlckZlZRIsChJoYXNfYnJpZGdlX2VuYW'
    'JsZWQYCCABKAhSEGhhc0JyaWRnZUVuYWJsZWQSJQoOYnJpZGdlX2VuYWJsZWQYCSABKAhSDWJy'
    'aWRnZUVuYWJsZWQ=');

@$core.Deprecated('Use adminUpdateSupportedMarketResponseDescriptor instead')
const AdminUpdateSupportedMarketResponse$json = {
  '1': 'AdminUpdateSupportedMarketResponse',
  '2': [
    {
      '1': 'market',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.QuidaxSupportedMarket',
      '10': 'market'
    },
  ],
};

/// Descriptor for `AdminUpdateSupportedMarketResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminUpdateSupportedMarketResponseDescriptor =
    $convert.base64Decode(
        'CiJBZG1pblVwZGF0ZVN1cHBvcnRlZE1hcmtldFJlc3BvbnNlEjEKBm1hcmtldBgBIAEoCzIZLn'
        'BiLlF1aWRheFN1cHBvcnRlZE1hcmtldFIGbWFya2V0');

@$core.Deprecated('Use adminAssetDescriptor instead')
const AdminAsset$json = {
  '1': 'AdminAsset',
  '2': [
    {'1': 'base_currency', '3': 1, '4': 1, '5': 9, '10': 'baseCurrency'},
    {'1': 'has_ngn_direct', '3': 2, '4': 1, '5': 8, '10': 'hasNgnDirect'},
    {'1': 'has_usdt_bridge', '3': 3, '4': 1, '5': 8, '10': 'hasUsdtBridge'},
    {'1': 'display_enabled', '3': 4, '4': 1, '5': 8, '10': 'displayEnabled'},
    {
      '1': 'display_disabled_reason',
      '3': 5,
      '4': 1,
      '5': 9,
      '10': 'displayDisabledReason'
    },
    {'1': 'updated_by', '3': 6, '4': 1, '5': 9, '10': 'updatedBy'},
    {'1': 'updated_at', '3': 7, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `AdminAsset`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminAssetDescriptor = $convert.base64Decode(
    'CgpBZG1pbkFzc2V0EiMKDWJhc2VfY3VycmVuY3kYASABKAlSDGJhc2VDdXJyZW5jeRIkCg5oYX'
    'NfbmduX2RpcmVjdBgCIAEoCFIMaGFzTmduRGlyZWN0EiYKD2hhc191c2R0X2JyaWRnZRgDIAEo'
    'CFINaGFzVXNkdEJyaWRnZRInCg9kaXNwbGF5X2VuYWJsZWQYBCABKAhSDmRpc3BsYXlFbmFibG'
    'VkEjYKF2Rpc3BsYXlfZGlzYWJsZWRfcmVhc29uGAUgASgJUhVkaXNwbGF5RGlzYWJsZWRSZWFz'
    'b24SHQoKdXBkYXRlZF9ieRgGIAEoCVIJdXBkYXRlZEJ5Eh0KCnVwZGF0ZWRfYXQYByABKAlSCX'
    'VwZGF0ZWRBdA==');

@$core.Deprecated('Use adminListAssetsRequestDescriptor instead')
const AdminListAssetsRequest$json = {
  '1': 'AdminListAssetsRequest',
};

/// Descriptor for `AdminListAssetsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListAssetsRequestDescriptor =
    $convert.base64Decode('ChZBZG1pbkxpc3RBc3NldHNSZXF1ZXN0');

@$core.Deprecated('Use adminListAssetsResponseDescriptor instead')
const AdminListAssetsResponse$json = {
  '1': 'AdminListAssetsResponse',
  '2': [
    {
      '1': 'assets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminAsset',
      '10': 'assets'
    },
    {'1': 'bridge_enabled', '3': 2, '4': 1, '5': 8, '10': 'bridgeEnabled'},
    {'1': 'hide_non_pairable', '3': 3, '4': 1, '5': 8, '10': 'hideNonPairable'},
  ],
};

/// Descriptor for `AdminListAssetsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListAssetsResponseDescriptor = $convert.base64Decode(
    'ChdBZG1pbkxpc3RBc3NldHNSZXNwb25zZRImCgZhc3NldHMYASADKAsyDi5wYi5BZG1pbkFzc2'
    'V0UgZhc3NldHMSJQoOYnJpZGdlX2VuYWJsZWQYAiABKAhSDWJyaWRnZUVuYWJsZWQSKgoRaGlk'
    'ZV9ub25fcGFpcmFibGUYAyABKAhSD2hpZGVOb25QYWlyYWJsZQ==');

@$core.Deprecated('Use adminSetAssetOverrideRequestDescriptor instead')
const AdminSetAssetOverrideRequest$json = {
  '1': 'AdminSetAssetOverrideRequest',
  '2': [
    {'1': 'base_currency', '3': 1, '4': 1, '5': 9, '10': 'baseCurrency'},
    {'1': 'display_enabled', '3': 2, '4': 1, '5': 8, '10': 'displayEnabled'},
    {
      '1': 'display_disabled_reason',
      '3': 3,
      '4': 1,
      '5': 9,
      '10': 'displayDisabledReason'
    },
  ],
};

/// Descriptor for `AdminSetAssetOverrideRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminSetAssetOverrideRequestDescriptor = $convert.base64Decode(
    'ChxBZG1pblNldEFzc2V0T3ZlcnJpZGVSZXF1ZXN0EiMKDWJhc2VfY3VycmVuY3kYASABKAlSDG'
    'Jhc2VDdXJyZW5jeRInCg9kaXNwbGF5X2VuYWJsZWQYAiABKAhSDmRpc3BsYXlFbmFibGVkEjYK'
    'F2Rpc3BsYXlfZGlzYWJsZWRfcmVhc29uGAMgASgJUhVkaXNwbGF5RGlzYWJsZWRSZWFzb24=');

@$core.Deprecated('Use adminSetAssetOverrideResponseDescriptor instead')
const AdminSetAssetOverrideResponse$json = {
  '1': 'AdminSetAssetOverrideResponse',
  '2': [
    {
      '1': 'asset',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.AdminAsset',
      '10': 'asset'
    },
  ],
};

/// Descriptor for `AdminSetAssetOverrideResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminSetAssetOverrideResponseDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pblNldEFzc2V0T3ZlcnJpZGVSZXNwb25zZRIkCgVhc3NldBgBIAEoCzIOLnBiLkFkbW'
        'luQXNzZXRSBWFzc2V0');

@$core.Deprecated('Use adminSetGlobalAssetVisibilityRequestDescriptor instead')
const AdminSetGlobalAssetVisibilityRequest$json = {
  '1': 'AdminSetGlobalAssetVisibilityRequest',
  '2': [
    {'1': 'hide_non_pairable', '3': 1, '4': 1, '5': 8, '10': 'hideNonPairable'},
  ],
};

/// Descriptor for `AdminSetGlobalAssetVisibilityRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminSetGlobalAssetVisibilityRequestDescriptor =
    $convert.base64Decode(
        'CiRBZG1pblNldEdsb2JhbEFzc2V0VmlzaWJpbGl0eVJlcXVlc3QSKgoRaGlkZV9ub25fcGFpcm'
        'FibGUYASABKAhSD2hpZGVOb25QYWlyYWJsZQ==');

@$core.Deprecated('Use adminSetGlobalAssetVisibilityResponseDescriptor instead')
const AdminSetGlobalAssetVisibilityResponse$json = {
  '1': 'AdminSetGlobalAssetVisibilityResponse',
  '2': [
    {'1': 'hide_non_pairable', '3': 1, '4': 1, '5': 8, '10': 'hideNonPairable'},
  ],
};

/// Descriptor for `AdminSetGlobalAssetVisibilityResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminSetGlobalAssetVisibilityResponseDescriptor =
    $convert.base64Decode(
        'CiVBZG1pblNldEdsb2JhbEFzc2V0VmlzaWJpbGl0eVJlc3BvbnNlEioKEWhpZGVfbm9uX3BhaX'
        'JhYmxlGAEgASgIUg9oaWRlTm9uUGFpcmFibGU=');

@$core.Deprecated('Use bridgeMetricsDescriptor instead')
const BridgeMetrics$json = {
  '1': 'BridgeMetrics',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'daily_volume_minor_ngn',
      '3': 2,
      '4': 1,
      '5': 3,
      '10': 'dailyVolumeMinorNgn'
    },
    {
      '1': 'daily_volume_cap_minor_ngn',
      '3': 3,
      '4': 1,
      '5': 3,
      '10': 'dailyVolumeCapMinorNgn'
    },
    {
      '1': 'daily_shortfall_minor_ngn',
      '3': 4,
      '4': 1,
      '5': 3,
      '10': 'dailyShortfallMinorNgn'
    },
    {
      '1': 'daily_shortfall_cap_minor_ngn',
      '3': 5,
      '4': 1,
      '5': 3,
      '10': 'dailyShortfallCapMinorNgn'
    },
    {
      '1': 'per_trade_cap_minor_ngn',
      '3': 6,
      '4': 1,
      '5': 3,
      '10': 'perTradeCapMinorNgn'
    },
    {
      '1': 'compensations_pending',
      '3': 7,
      '4': 1,
      '5': 5,
      '10': 'compensationsPending'
    },
    {
      '1': 'compensations_completed_24h',
      '3': 8,
      '4': 1,
      '5': 5,
      '10': 'compensationsCompleted24h'
    },
    {
      '1': 'compensations_manual_review',
      '3': 9,
      '4': 1,
      '5': 5,
      '10': 'compensationsManualReview'
    },
    {
      '1': 'intermediate_currency',
      '3': 10,
      '4': 1,
      '5': 9,
      '10': 'intermediateCurrency'
    },
    {
      '1': 'leg_drift_tolerance_bps',
      '3': 11,
      '4': 1,
      '5': 5,
      '10': 'legDriftToleranceBps'
    },
  ],
};

/// Descriptor for `BridgeMetrics`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bridgeMetricsDescriptor = $convert.base64Decode(
    'Cg1CcmlkZ2VNZXRyaWNzEhgKB2VuYWJsZWQYASABKAhSB2VuYWJsZWQSMwoWZGFpbHlfdm9sdW'
    '1lX21pbm9yX25nbhgCIAEoA1ITZGFpbHlWb2x1bWVNaW5vck5nbhI6ChpkYWlseV92b2x1bWVf'
    'Y2FwX21pbm9yX25nbhgDIAEoA1IWZGFpbHlWb2x1bWVDYXBNaW5vck5nbhI5ChlkYWlseV9zaG'
    '9ydGZhbGxfbWlub3JfbmduGAQgASgDUhZkYWlseVNob3J0ZmFsbE1pbm9yTmduEkAKHWRhaWx5'
    'X3Nob3J0ZmFsbF9jYXBfbWlub3JfbmduGAUgASgDUhlkYWlseVNob3J0ZmFsbENhcE1pbm9yTm'
    'duEjQKF3Blcl90cmFkZV9jYXBfbWlub3JfbmduGAYgASgDUhNwZXJUcmFkZUNhcE1pbm9yTmdu'
    'EjMKFWNvbXBlbnNhdGlvbnNfcGVuZGluZxgHIAEoBVIUY29tcGVuc2F0aW9uc1BlbmRpbmcSPg'
    'obY29tcGVuc2F0aW9uc19jb21wbGV0ZWRfMjRoGAggASgFUhljb21wZW5zYXRpb25zQ29tcGxl'
    'dGVkMjRoEj4KG2NvbXBlbnNhdGlvbnNfbWFudWFsX3JldmlldxgJIAEoBVIZY29tcGVuc2F0aW'
    '9uc01hbnVhbFJldmlldxIzChVpbnRlcm1lZGlhdGVfY3VycmVuY3kYCiABKAlSFGludGVybWVk'
    'aWF0ZUN1cnJlbmN5EjUKF2xlZ19kcmlmdF90b2xlcmFuY2VfYnBzGAsgASgFUhRsZWdEcmlmdF'
    'RvbGVyYW5jZUJwcw==');

@$core.Deprecated('Use adminGetBridgeMetricsRequestDescriptor instead')
const AdminGetBridgeMetricsRequest$json = {
  '1': 'AdminGetBridgeMetricsRequest',
};

/// Descriptor for `AdminGetBridgeMetricsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetBridgeMetricsRequestDescriptor =
    $convert.base64Decode('ChxBZG1pbkdldEJyaWRnZU1ldHJpY3NSZXF1ZXN0');

@$core.Deprecated('Use adminGetBridgeMetricsResponseDescriptor instead')
const AdminGetBridgeMetricsResponse$json = {
  '1': 'AdminGetBridgeMetricsResponse',
  '2': [
    {
      '1': 'metrics',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.BridgeMetrics',
      '10': 'metrics'
    },
  ],
};

/// Descriptor for `AdminGetBridgeMetricsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetBridgeMetricsResponseDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pbkdldEJyaWRnZU1ldHJpY3NSZXNwb25zZRIrCgdtZXRyaWNzGAEgASgLMhEucGIuQn'
        'JpZGdlTWV0cmljc1IHbWV0cmljcw==');

@$core.Deprecated('Use adminToggleBridgeRequestDescriptor instead')
const AdminToggleBridgeRequest$json = {
  '1': 'AdminToggleBridgeRequest',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `AdminToggleBridgeRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminToggleBridgeRequestDescriptor =
    $convert.base64Decode(
        'ChhBZG1pblRvZ2dsZUJyaWRnZVJlcXVlc3QSGAoHZW5hYmxlZBgBIAEoCFIHZW5hYmxlZBIWCg'
        'ZyZWFzb24YAiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use adminToggleBridgeResponseDescriptor instead')
const AdminToggleBridgeResponse$json = {
  '1': 'AdminToggleBridgeResponse',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
  ],
};

/// Descriptor for `AdminToggleBridgeResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminToggleBridgeResponseDescriptor =
    $convert.base64Decode(
        'ChlBZG1pblRvZ2dsZUJyaWRnZVJlc3BvbnNlEhgKB2VuYWJsZWQYASABKAhSB2VuYWJsZWQ=');

@$core.Deprecated('Use bridgeCompensationDescriptor instead')
const BridgeCompensation$json = {
  '1': 'BridgeCompensation',
  '2': [
    {
      '1': 'swap_transaction_id',
      '3': 1,
      '4': 1,
      '5': 9,
      '10': 'swapTransactionId'
    },
    {
      '1': 'lazervault_user_id',
      '3': 2,
      '4': 1,
      '5': 9,
      '10': 'lazervaultUserId'
    },
    {'1': 'from_currency', '3': 3, '4': 1, '5': 9, '10': 'fromCurrency'},
    {'1': 'to_currency', '3': 4, '4': 1, '5': 9, '10': 'toCurrency'},
    {'1': 'from_amount', '3': 5, '4': 1, '5': 9, '10': 'fromAmount'},
    {
      '1': 'leg_1_quidax_swap_id',
      '3': 6,
      '4': 1,
      '5': 9,
      '10': 'leg1QuidaxSwapId'
    },
    {
      '1': 'leg_1_received_amount',
      '3': 7,
      '4': 1,
      '5': 9,
      '10': 'leg1ReceivedAmount'
    },
    {
      '1': 'compensation_status',
      '3': 8,
      '4': 1,
      '5': 9,
      '10': 'compensationStatus'
    },
    {
      '1': 'compensation_quidax_id',
      '3': 9,
      '4': 1,
      '5': 9,
      '10': 'compensationQuidaxId'
    },
    {
      '1': 'compensation_received_amount',
      '3': 10,
      '4': 1,
      '5': 9,
      '10': 'compensationReceivedAmount'
    },
    {
      '1': 'compensation_shortfall_minor',
      '3': 11,
      '4': 1,
      '5': 3,
      '10': 'compensationShortfallMinor'
    },
    {
      '1': 'compensation_attempts',
      '3': 12,
      '4': 1,
      '5': 5,
      '10': 'compensationAttempts'
    },
    {
      '1': 'compensation_attempted_at',
      '3': 13,
      '4': 1,
      '5': 9,
      '10': 'compensationAttemptedAt'
    },
    {
      '1': 'compensation_completed_at',
      '3': 14,
      '4': 1,
      '5': 9,
      '10': 'compensationCompletedAt'
    },
    {
      '1': 'compensation_failure_reason',
      '3': 15,
      '4': 1,
      '5': 9,
      '10': 'compensationFailureReason'
    },
    {'1': 'created_at', '3': 16, '4': 1, '5': 9, '10': 'createdAt'},
  ],
};

/// Descriptor for `BridgeCompensation`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List bridgeCompensationDescriptor = $convert.base64Decode(
    'ChJCcmlkZ2VDb21wZW5zYXRpb24SLgoTc3dhcF90cmFuc2FjdGlvbl9pZBgBIAEoCVIRc3dhcF'
    'RyYW5zYWN0aW9uSWQSLAoSbGF6ZXJ2YXVsdF91c2VyX2lkGAIgASgJUhBsYXplcnZhdWx0VXNl'
    'cklkEiMKDWZyb21fY3VycmVuY3kYAyABKAlSDGZyb21DdXJyZW5jeRIfCgt0b19jdXJyZW5jeR'
    'gEIAEoCVIKdG9DdXJyZW5jeRIfCgtmcm9tX2Ftb3VudBgFIAEoCVIKZnJvbUFtb3VudBIuChRs'
    'ZWdfMV9xdWlkYXhfc3dhcF9pZBgGIAEoCVIQbGVnMVF1aWRheFN3YXBJZBIxChVsZWdfMV9yZW'
    'NlaXZlZF9hbW91bnQYByABKAlSEmxlZzFSZWNlaXZlZEFtb3VudBIvChNjb21wZW5zYXRpb25f'
    'c3RhdHVzGAggASgJUhJjb21wZW5zYXRpb25TdGF0dXMSNAoWY29tcGVuc2F0aW9uX3F1aWRheF'
    '9pZBgJIAEoCVIUY29tcGVuc2F0aW9uUXVpZGF4SWQSQAocY29tcGVuc2F0aW9uX3JlY2VpdmVk'
    'X2Ftb3VudBgKIAEoCVIaY29tcGVuc2F0aW9uUmVjZWl2ZWRBbW91bnQSQAocY29tcGVuc2F0aW'
    '9uX3Nob3J0ZmFsbF9taW5vchgLIAEoA1IaY29tcGVuc2F0aW9uU2hvcnRmYWxsTWlub3ISMwoV'
    'Y29tcGVuc2F0aW9uX2F0dGVtcHRzGAwgASgFUhRjb21wZW5zYXRpb25BdHRlbXB0cxI6Chljb2'
    '1wZW5zYXRpb25fYXR0ZW1wdGVkX2F0GA0gASgJUhdjb21wZW5zYXRpb25BdHRlbXB0ZWRBdBI6'
    'Chljb21wZW5zYXRpb25fY29tcGxldGVkX2F0GA4gASgJUhdjb21wZW5zYXRpb25Db21wbGV0ZW'
    'RBdBI+Chtjb21wZW5zYXRpb25fZmFpbHVyZV9yZWFzb24YDyABKAlSGWNvbXBlbnNhdGlvbkZh'
    'aWx1cmVSZWFzb24SHQoKY3JlYXRlZF9hdBgQIAEoCVIJY3JlYXRlZEF0');

@$core.Deprecated('Use adminListCompensationsRequestDescriptor instead')
const AdminListCompensationsRequest$json = {
  '1': 'AdminListCompensationsRequest',
  '2': [
    {'1': 'status_filter', '3': 1, '4': 1, '5': 9, '10': 'statusFilter'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListCompensationsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListCompensationsRequestDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pbkxpc3RDb21wZW5zYXRpb25zUmVxdWVzdBIjCg1zdGF0dXNfZmlsdGVyGAEgASgJUg'
        'xzdGF0dXNGaWx0ZXISEgoEcGFnZRgCIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgDIAEoBVIHcGVy'
        'UGFnZQ==');

@$core.Deprecated('Use adminListCompensationsResponseDescriptor instead')
const AdminListCompensationsResponse$json = {
  '1': 'AdminListCompensationsResponse',
  '2': [
    {
      '1': 'compensations',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.BridgeCompensation',
      '10': 'compensations'
    },
    {'1': 'total_items', '3': 2, '4': 1, '5': 5, '10': 'totalItems'},
    {'1': 'current_page', '3': 3, '4': 1, '5': 5, '10': 'currentPage'},
    {'1': 'total_pages', '3': 4, '4': 1, '5': 5, '10': 'totalPages'},
  ],
};

/// Descriptor for `AdminListCompensationsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListCompensationsResponseDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pbkxpc3RDb21wZW5zYXRpb25zUmVzcG9uc2USPAoNY29tcGVuc2F0aW9ucxgBIAMoCz'
        'IWLnBiLkJyaWRnZUNvbXBlbnNhdGlvblINY29tcGVuc2F0aW9ucxIfCgt0b3RhbF9pdGVtcxgC'
        'IAEoBVIKdG90YWxJdGVtcxIhCgxjdXJyZW50X3BhZ2UYAyABKAVSC2N1cnJlbnRQYWdlEh8KC3'
        'RvdGFsX3BhZ2VzGAQgASgFUgp0b3RhbFBhZ2Vz');

@$core.Deprecated('Use adminGetCompensationDetailRequestDescriptor instead')
const AdminGetCompensationDetailRequest$json = {
  '1': 'AdminGetCompensationDetailRequest',
  '2': [
    {
      '1': 'swap_transaction_id',
      '3': 1,
      '4': 1,
      '5': 9,
      '10': 'swapTransactionId'
    },
  ],
};

/// Descriptor for `AdminGetCompensationDetailRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetCompensationDetailRequestDescriptor =
    $convert.base64Decode(
        'CiFBZG1pbkdldENvbXBlbnNhdGlvbkRldGFpbFJlcXVlc3QSLgoTc3dhcF90cmFuc2FjdGlvbl'
        '9pZBgBIAEoCVIRc3dhcFRyYW5zYWN0aW9uSWQ=');

@$core.Deprecated('Use adminGetCompensationDetailResponseDescriptor instead')
const AdminGetCompensationDetailResponse$json = {
  '1': 'AdminGetCompensationDetailResponse',
  '2': [
    {
      '1': 'compensation',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.BridgeCompensation',
      '10': 'compensation'
    },
  ],
};

/// Descriptor for `AdminGetCompensationDetailResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminGetCompensationDetailResponseDescriptor =
    $convert.base64Decode(
        'CiJBZG1pbkdldENvbXBlbnNhdGlvbkRldGFpbFJlc3BvbnNlEjoKDGNvbXBlbnNhdGlvbhgBIA'
        'EoCzIWLnBiLkJyaWRnZUNvbXBlbnNhdGlvblIMY29tcGVuc2F0aW9u');

@$core.Deprecated('Use adminRetryCompensationRequestDescriptor instead')
const AdminRetryCompensationRequest$json = {
  '1': 'AdminRetryCompensationRequest',
  '2': [
    {
      '1': 'swap_transaction_id',
      '3': 1,
      '4': 1,
      '5': 9,
      '10': 'swapTransactionId'
    },
  ],
};

/// Descriptor for `AdminRetryCompensationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminRetryCompensationRequestDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pblJldHJ5Q29tcGVuc2F0aW9uUmVxdWVzdBIuChNzd2FwX3RyYW5zYWN0aW9uX2lkGA'
        'EgASgJUhFzd2FwVHJhbnNhY3Rpb25JZA==');

@$core.Deprecated('Use adminRetryCompensationResponseDescriptor instead')
const AdminRetryCompensationResponse$json = {
  '1': 'AdminRetryCompensationResponse',
  '2': [
    {'1': 'queued', '3': 1, '4': 1, '5': 8, '10': 'queued'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `AdminRetryCompensationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminRetryCompensationResponseDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pblJldHJ5Q29tcGVuc2F0aW9uUmVzcG9uc2USFgoGcXVldWVkGAEgASgIUgZxdWV1ZW'
        'QSFgoGc3RhdHVzGAIgASgJUgZzdGF0dXM=');

@$core.Deprecated('Use adminWriteOffCompensationRequestDescriptor instead')
const AdminWriteOffCompensationRequest$json = {
  '1': 'AdminWriteOffCompensationRequest',
  '2': [
    {
      '1': 'swap_transaction_id',
      '3': 1,
      '4': 1,
      '5': 9,
      '10': 'swapTransactionId'
    },
    {'1': 'reason', '3': 2, '4': 1, '5': 9, '10': 'reason'},
  ],
};

/// Descriptor for `AdminWriteOffCompensationRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminWriteOffCompensationRequestDescriptor =
    $convert.base64Decode(
        'CiBBZG1pbldyaXRlT2ZmQ29tcGVuc2F0aW9uUmVxdWVzdBIuChNzd2FwX3RyYW5zYWN0aW9uX2'
        'lkGAEgASgJUhFzd2FwVHJhbnNhY3Rpb25JZBIWCgZyZWFzb24YAiABKAlSBnJlYXNvbg==');

@$core.Deprecated('Use adminWriteOffCompensationResponseDescriptor instead')
const AdminWriteOffCompensationResponse$json = {
  '1': 'AdminWriteOffCompensationResponse',
  '2': [
    {'1': 'ok', '3': 1, '4': 1, '5': 8, '10': 'ok'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `AdminWriteOffCompensationResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminWriteOffCompensationResponseDescriptor =
    $convert.base64Decode(
        'CiFBZG1pbldyaXRlT2ZmQ29tcGVuc2F0aW9uUmVzcG9uc2USDgoCb2sYASABKAhSAm9rEhYKBn'
        'N0YXR1cxgCIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use priceAlertWorkerRunDescriptor instead')
const PriceAlertWorkerRun$json = {
  '1': 'PriceAlertWorkerRun',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'started_at',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'startedAt'
    },
    {
      '1': 'finished_at',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'finishedAt'
    },
    {'1': 'evaluated', '3': 4, '4': 1, '5': 5, '10': 'evaluated'},
    {'1': 'fired', '3': 5, '4': 1, '5': 5, '10': 'fired'},
    {'1': 'errors', '3': 6, '4': 1, '5': 5, '10': 'errors'},
    {'1': 'error_msgs', '3': 7, '4': 3, '5': 9, '10': 'errorMsgs'},
    {'1': 'duration_ms', '3': 8, '4': 1, '5': 5, '10': 'durationMs'},
  ],
};

/// Descriptor for `PriceAlertWorkerRun`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List priceAlertWorkerRunDescriptor = $convert.base64Decode(
    'ChNQcmljZUFsZXJ0V29ya2VyUnVuEg4KAmlkGAEgASgJUgJpZBI5CgpzdGFydGVkX2F0GAIgAS'
    'gLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcFIJc3RhcnRlZEF0EjsKC2ZpbmlzaGVkX2F0'
    'GAMgASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcFIKZmluaXNoZWRBdBIcCglldmFsdW'
    'F0ZWQYBCABKAVSCWV2YWx1YXRlZBIUCgVmaXJlZBgFIAEoBVIFZmlyZWQSFgoGZXJyb3JzGAYg'
    'ASgFUgZlcnJvcnMSHQoKZXJyb3JfbXNncxgHIAMoCVIJZXJyb3JNc2dzEh8KC2R1cmF0aW9uX2'
    '1zGAggASgFUgpkdXJhdGlvbk1z');

@$core.Deprecated('Use getPriceAlertWorkerStatusRequestDescriptor instead')
const GetPriceAlertWorkerStatusRequest$json = {
  '1': 'GetPriceAlertWorkerStatusRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `GetPriceAlertWorkerStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPriceAlertWorkerStatusRequestDescriptor =
    $convert.base64Decode(
        'CiBHZXRQcmljZUFsZXJ0V29ya2VyU3RhdHVzUmVxdWVzdBIUCgVsaW1pdBgBIAEoBVIFbGltaX'
        'Q=');

@$core.Deprecated('Use getPriceAlertWorkerStatusResponseDescriptor instead')
const GetPriceAlertWorkerStatusResponse$json = {
  '1': 'GetPriceAlertWorkerStatusResponse',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'poll_interval_seconds',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'pollIntervalSeconds'
    },
    {'1': 'batch_size', '3': 3, '4': 1, '5': 5, '10': 'batchSize'},
    {
      '1': 'total_active_alerts',
      '3': 4,
      '4': 1,
      '5': 5,
      '10': 'totalActiveAlerts'
    },
    {
      '1': 'last_run',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pb.PriceAlertWorkerRun',
      '10': 'lastRun'
    },
    {
      '1': 'recent_runs',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.pb.PriceAlertWorkerRun',
      '10': 'recentRuns'
    },
  ],
};

/// Descriptor for `GetPriceAlertWorkerStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getPriceAlertWorkerStatusResponseDescriptor = $convert.base64Decode(
    'CiFHZXRQcmljZUFsZXJ0V29ya2VyU3RhdHVzUmVzcG9uc2USGAoHZW5hYmxlZBgBIAEoCFIHZW'
    '5hYmxlZBIyChVwb2xsX2ludGVydmFsX3NlY29uZHMYAiABKAVSE3BvbGxJbnRlcnZhbFNlY29u'
    'ZHMSHQoKYmF0Y2hfc2l6ZRgDIAEoBVIJYmF0Y2hTaXplEi4KE3RvdGFsX2FjdGl2ZV9hbGVydH'
    'MYBCABKAVSEXRvdGFsQWN0aXZlQWxlcnRzEjIKCGxhc3RfcnVuGAUgASgLMhcucGIuUHJpY2VB'
    'bGVydFdvcmtlclJ1blIHbGFzdFJ1bhI4CgtyZWNlbnRfcnVucxgGIAMoCzIXLnBiLlByaWNlQW'
    'xlcnRXb3JrZXJSdW5SCnJlY2VudFJ1bnM=');

@$core.Deprecated('Use updatePriceAlertWorkerConfigRequestDescriptor instead')
const UpdatePriceAlertWorkerConfigRequest$json = {
  '1': 'UpdatePriceAlertWorkerConfigRequest',
  '2': [
    {'1': 'has_enabled', '3': 1, '4': 1, '5': 8, '10': 'hasEnabled'},
    {'1': 'enabled', '3': 2, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'has_poll_interval_seconds',
      '3': 3,
      '4': 1,
      '5': 8,
      '10': 'hasPollIntervalSeconds'
    },
    {
      '1': 'poll_interval_seconds',
      '3': 4,
      '4': 1,
      '5': 5,
      '10': 'pollIntervalSeconds'
    },
    {'1': 'has_batch_size', '3': 5, '4': 1, '5': 8, '10': 'hasBatchSize'},
    {'1': 'batch_size', '3': 6, '4': 1, '5': 5, '10': 'batchSize'},
  ],
};

/// Descriptor for `UpdatePriceAlertWorkerConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updatePriceAlertWorkerConfigRequestDescriptor = $convert.base64Decode(
    'CiNVcGRhdGVQcmljZUFsZXJ0V29ya2VyQ29uZmlnUmVxdWVzdBIfCgtoYXNfZW5hYmxlZBgBIA'
    'EoCFIKaGFzRW5hYmxlZBIYCgdlbmFibGVkGAIgASgIUgdlbmFibGVkEjkKGWhhc19wb2xsX2lu'
    'dGVydmFsX3NlY29uZHMYAyABKAhSFmhhc1BvbGxJbnRlcnZhbFNlY29uZHMSMgoVcG9sbF9pbn'
    'RlcnZhbF9zZWNvbmRzGAQgASgFUhNwb2xsSW50ZXJ2YWxTZWNvbmRzEiQKDmhhc19iYXRjaF9z'
    'aXplGAUgASgIUgxoYXNCYXRjaFNpemUSHQoKYmF0Y2hfc2l6ZRgGIAEoBVIJYmF0Y2hTaXpl');

@$core.Deprecated('Use updatePriceAlertWorkerConfigResponseDescriptor instead')
const UpdatePriceAlertWorkerConfigResponse$json = {
  '1': 'UpdatePriceAlertWorkerConfigResponse',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'poll_interval_seconds',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'pollIntervalSeconds'
    },
    {'1': 'batch_size', '3': 3, '4': 1, '5': 5, '10': 'batchSize'},
  ],
};

/// Descriptor for `UpdatePriceAlertWorkerConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updatePriceAlertWorkerConfigResponseDescriptor =
    $convert.base64Decode(
        'CiRVcGRhdGVQcmljZUFsZXJ0V29ya2VyQ29uZmlnUmVzcG9uc2USGAoHZW5hYmxlZBgBIAEoCF'
        'IHZW5hYmxlZBIyChVwb2xsX2ludGVydmFsX3NlY29uZHMYAiABKAVSE3BvbGxJbnRlcnZhbFNl'
        'Y29uZHMSHQoKYmF0Y2hfc2l6ZRgDIAEoBVIJYmF0Y2hTaXpl');

@$core.Deprecated('Use triggerPriceAlertWorkerNowRequestDescriptor instead')
const TriggerPriceAlertWorkerNowRequest$json = {
  '1': 'TriggerPriceAlertWorkerNowRequest',
};

/// Descriptor for `TriggerPriceAlertWorkerNowRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List triggerPriceAlertWorkerNowRequestDescriptor =
    $convert.base64Decode('CiFUcmlnZ2VyUHJpY2VBbGVydFdvcmtlck5vd1JlcXVlc3Q=');

@$core.Deprecated('Use triggerPriceAlertWorkerNowResponseDescriptor instead')
const TriggerPriceAlertWorkerNowResponse$json = {
  '1': 'TriggerPriceAlertWorkerNowResponse',
  '2': [
    {
      '1': 'run',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.PriceAlertWorkerRun',
      '10': 'run'
    },
  ],
};

/// Descriptor for `TriggerPriceAlertWorkerNowResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List triggerPriceAlertWorkerNowResponseDescriptor =
    $convert.base64Decode(
        'CiJUcmlnZ2VyUHJpY2VBbGVydFdvcmtlck5vd1Jlc3BvbnNlEikKA3J1bhgBIAEoCzIXLnBiLl'
        'ByaWNlQWxlcnRXb3JrZXJSdW5SA3J1bg==');

@$core.Deprecated('Use adminPriceAlertRecordDescriptor instead')
const AdminPriceAlertRecord$json = {
  '1': 'AdminPriceAlertRecord',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'crypto_id', '3': 3, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'crypto_symbol', '3': 4, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'target_price', '3': 5, '4': 1, '5': 1, '10': 'targetPrice'},
    {'1': 'direction', '3': 6, '4': 1, '5': 9, '10': 'direction'},
    {'1': 'fiat_currency', '3': 7, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'is_active', '3': 8, '4': 1, '5': 8, '10': 'isActive'},
    {'1': 'is_triggered', '3': 9, '4': 1, '5': 8, '10': 'isTriggered'},
    {
      '1': 'created_at',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'triggered_at',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'triggeredAt'
    },
  ],
};

/// Descriptor for `AdminPriceAlertRecord`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminPriceAlertRecordDescriptor = $convert.base64Decode(
    'ChVBZG1pblByaWNlQWxlcnRSZWNvcmQSDgoCaWQYASABKAlSAmlkEhcKB3VzZXJfaWQYAiABKA'
    'lSBnVzZXJJZBIbCgljcnlwdG9faWQYAyABKAlSCGNyeXB0b0lkEiMKDWNyeXB0b19zeW1ib2wY'
    'BCABKAlSDGNyeXB0b1N5bWJvbBIhCgx0YXJnZXRfcHJpY2UYBSABKAFSC3RhcmdldFByaWNlEh'
    'wKCWRpcmVjdGlvbhgGIAEoCVIJZGlyZWN0aW9uEiMKDWZpYXRfY3VycmVuY3kYByABKAlSDGZp'
    'YXRDdXJyZW5jeRIbCglpc19hY3RpdmUYCCABKAhSCGlzQWN0aXZlEiEKDGlzX3RyaWdnZXJlZB'
    'gJIAEoCFILaXNUcmlnZ2VyZWQSOQoKY3JlYXRlZF9hdBgKIAEoCzIaLmdvb2dsZS5wcm90b2J1'
    'Zi5UaW1lc3RhbXBSCWNyZWF0ZWRBdBI9Cgx0cmlnZ2VyZWRfYXQYCyABKAsyGi5nb29nbGUucH'
    'JvdG9idWYuVGltZXN0YW1wUgt0cmlnZ2VyZWRBdA==');

@$core.Deprecated('Use adminListPriceAlertsRequestDescriptor instead')
const AdminListPriceAlertsRequest$json = {
  '1': 'AdminListPriceAlertsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'symbol', '3': 2, '4': 1, '5': 9, '10': 'symbol'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
    {'1': 'page', '3': 4, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 5, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListPriceAlertsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListPriceAlertsRequestDescriptor =
    $convert.base64Decode(
        'ChtBZG1pbkxpc3RQcmljZUFsZXJ0c1JlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEh'
        'YKBnN5bWJvbBgCIAEoCVIGc3ltYm9sEhYKBnN0YXR1cxgDIAEoCVIGc3RhdHVzEhIKBHBhZ2UY'
        'BCABKAVSBHBhZ2USGQoIcGVyX3BhZ2UYBSABKAVSB3BlclBhZ2U=');

@$core.Deprecated('Use adminListPriceAlertsResponseDescriptor instead')
const AdminListPriceAlertsResponse$json = {
  '1': 'AdminListPriceAlertsResponse',
  '2': [
    {
      '1': 'alerts',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminPriceAlertRecord',
      '10': 'alerts'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListPriceAlertsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListPriceAlertsResponseDescriptor =
    $convert.base64Decode(
        'ChxBZG1pbkxpc3RQcmljZUFsZXJ0c1Jlc3BvbnNlEjEKBmFsZXJ0cxgBIAMoCzIZLnBiLkFkbW'
        'luUHJpY2VBbGVydFJlY29yZFIGYWxlcnRzEhQKBXRvdGFsGAIgASgFUgV0b3RhbBISCgRwYWdl'
        'GAMgASgFUgRwYWdlEhkKCHBlcl9wYWdlGAQgASgFUgdwZXJQYWdl');

@$core.Deprecated('Use adminForceTriggerPriceAlertRequestDescriptor instead')
const AdminForceTriggerPriceAlertRequest$json = {
  '1': 'AdminForceTriggerPriceAlertRequest',
  '2': [
    {'1': 'alert_id', '3': 1, '4': 1, '5': 9, '10': 'alertId'},
  ],
};

/// Descriptor for `AdminForceTriggerPriceAlertRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminForceTriggerPriceAlertRequestDescriptor =
    $convert.base64Decode(
        'CiJBZG1pbkZvcmNlVHJpZ2dlclByaWNlQWxlcnRSZXF1ZXN0EhkKCGFsZXJ0X2lkGAEgASgJUg'
        'dhbGVydElk');

@$core.Deprecated('Use adminForceTriggerPriceAlertResponseDescriptor instead')
const AdminForceTriggerPriceAlertResponse$json = {
  '1': 'AdminForceTriggerPriceAlertResponse',
  '2': [
    {
      '1': 'alert',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.AdminPriceAlertRecord',
      '10': 'alert'
    },
  ],
};

/// Descriptor for `AdminForceTriggerPriceAlertResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminForceTriggerPriceAlertResponseDescriptor =
    $convert.base64Decode(
        'CiNBZG1pbkZvcmNlVHJpZ2dlclByaWNlQWxlcnRSZXNwb25zZRIvCgVhbGVydBgBIAEoCzIZLn'
        'BiLkFkbWluUHJpY2VBbGVydFJlY29yZFIFYWxlcnQ=');

@$core.Deprecated('Use adminDisablePriceAlertRequestDescriptor instead')
const AdminDisablePriceAlertRequest$json = {
  '1': 'AdminDisablePriceAlertRequest',
  '2': [
    {'1': 'alert_id', '3': 1, '4': 1, '5': 9, '10': 'alertId'},
  ],
};

/// Descriptor for `AdminDisablePriceAlertRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminDisablePriceAlertRequestDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pbkRpc2FibGVQcmljZUFsZXJ0UmVxdWVzdBIZCghhbGVydF9pZBgBIAEoCVIHYWxlcn'
        'RJZA==');

@$core.Deprecated('Use adminDisablePriceAlertResponseDescriptor instead')
const AdminDisablePriceAlertResponse$json = {
  '1': 'AdminDisablePriceAlertResponse',
  '2': [
    {
      '1': 'alert',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.AdminPriceAlertRecord',
      '10': 'alert'
    },
  ],
};

/// Descriptor for `AdminDisablePriceAlertResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminDisablePriceAlertResponseDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pbkRpc2FibGVQcmljZUFsZXJ0UmVzcG9uc2USLwoFYWxlcnQYASABKAsyGS5wYi5BZG'
        '1pblByaWNlQWxlcnRSZWNvcmRSBWFsZXJ0');

@$core.Deprecated('Use autoOrderDescriptor instead')
const AutoOrder$json = {
  '1': 'AutoOrder',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'side', '3': 2, '4': 1, '5': 9, '10': 'side'},
    {'1': 'crypto_id', '3': 3, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'crypto_symbol', '3': 4, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'fiat_currency', '3': 5, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {
      '1': 'trigger_direction',
      '3': 6,
      '4': 1,
      '5': 9,
      '10': 'triggerDirection'
    },
    {'1': 'target_price', '3': 7, '4': 1, '5': 1, '10': 'targetPrice'},
    {'1': 'amount_minor', '3': 8, '4': 1, '5': 3, '10': 'amountMinor'},
    {'1': 'status', '3': 9, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'swap_transaction_id',
      '3': 10,
      '4': 1,
      '5': 9,
      '10': 'swapTransactionId'
    },
    {'1': 'last_error', '3': 11, '4': 1, '5': 9, '10': 'lastError'},
    {
      '1': 'created_at',
      '3': 12,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'triggered_at',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'triggeredAt'
    },
    {
      '1': 'completed_at',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'completedAt'
    },
    {
      '1': 'expires_at',
      '3': 15,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'expiresAt'
    },
  ],
};

/// Descriptor for `AutoOrder`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List autoOrderDescriptor = $convert.base64Decode(
    'CglBdXRvT3JkZXISDgoCaWQYASABKAlSAmlkEhIKBHNpZGUYAiABKAlSBHNpZGUSGwoJY3J5cH'
    'RvX2lkGAMgASgJUghjcnlwdG9JZBIjCg1jcnlwdG9fc3ltYm9sGAQgASgJUgxjcnlwdG9TeW1i'
    'b2wSIwoNZmlhdF9jdXJyZW5jeRgFIAEoCVIMZmlhdEN1cnJlbmN5EisKEXRyaWdnZXJfZGlyZW'
    'N0aW9uGAYgASgJUhB0cmlnZ2VyRGlyZWN0aW9uEiEKDHRhcmdldF9wcmljZRgHIAEoAVILdGFy'
    'Z2V0UHJpY2USIQoMYW1vdW50X21pbm9yGAggASgDUgthbW91bnRNaW5vchIWCgZzdGF0dXMYCS'
    'ABKAlSBnN0YXR1cxIuChNzd2FwX3RyYW5zYWN0aW9uX2lkGAogASgJUhFzd2FwVHJhbnNhY3Rp'
    'b25JZBIdCgpsYXN0X2Vycm9yGAsgASgJUglsYXN0RXJyb3ISOQoKY3JlYXRlZF9hdBgMIAEoCz'
    'IaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCWNyZWF0ZWRBdBI9Cgx0cmlnZ2VyZWRfYXQY'
    'DSABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgt0cmlnZ2VyZWRBdBI9Cgxjb21wbG'
    'V0ZWRfYXQYDiABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgtjb21wbGV0ZWRBdBI5'
    'CgpleHBpcmVzX2F0GA8gASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcFIJZXhwaXJlc0'
    'F0');

@$core.Deprecated('Use createAutoOrderRequestDescriptor instead')
const CreateAutoOrderRequest$json = {
  '1': 'CreateAutoOrderRequest',
  '2': [
    {'1': 'account_id', '3': 1, '4': 1, '5': 9, '10': 'accountId'},
    {'1': 'side', '3': 2, '4': 1, '5': 9, '10': 'side'},
    {'1': 'crypto_id', '3': 3, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'fiat_currency', '3': 4, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {
      '1': 'trigger_direction',
      '3': 5,
      '4': 1,
      '5': 9,
      '10': 'triggerDirection'
    },
    {'1': 'target_price', '3': 6, '4': 1, '5': 1, '10': 'targetPrice'},
    {'1': 'amount_minor', '3': 7, '4': 1, '5': 3, '10': 'amountMinor'},
    {'1': 'transaction_pin', '3': 8, '4': 1, '5': 9, '10': 'transactionPin'},
    {'1': 'idempotency_key', '3': 9, '4': 1, '5': 9, '10': 'idempotencyKey'},
    {
      '1': 'expires_in_seconds',
      '3': 10,
      '4': 1,
      '5': 3,
      '10': 'expiresInSeconds'
    },
  ],
};

/// Descriptor for `CreateAutoOrderRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createAutoOrderRequestDescriptor = $convert.base64Decode(
    'ChZDcmVhdGVBdXRvT3JkZXJSZXF1ZXN0Eh0KCmFjY291bnRfaWQYASABKAlSCWFjY291bnRJZB'
    'ISCgRzaWRlGAIgASgJUgRzaWRlEhsKCWNyeXB0b19pZBgDIAEoCVIIY3J5cHRvSWQSIwoNZmlh'
    'dF9jdXJyZW5jeRgEIAEoCVIMZmlhdEN1cnJlbmN5EisKEXRyaWdnZXJfZGlyZWN0aW9uGAUgAS'
    'gJUhB0cmlnZ2VyRGlyZWN0aW9uEiEKDHRhcmdldF9wcmljZRgGIAEoAVILdGFyZ2V0UHJpY2US'
    'IQoMYW1vdW50X21pbm9yGAcgASgDUgthbW91bnRNaW5vchInCg90cmFuc2FjdGlvbl9waW4YCC'
    'ABKAlSDnRyYW5zYWN0aW9uUGluEicKD2lkZW1wb3RlbmN5X2tleRgJIAEoCVIOaWRlbXBvdGVu'
    'Y3lLZXkSLAoSZXhwaXJlc19pbl9zZWNvbmRzGAogASgDUhBleHBpcmVzSW5TZWNvbmRz');

@$core.Deprecated('Use createAutoOrderResponseDescriptor instead')
const CreateAutoOrderResponse$json = {
  '1': 'CreateAutoOrderResponse',
  '2': [
    {
      '1': 'order',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.AutoOrder',
      '10': 'order'
    },
  ],
};

/// Descriptor for `CreateAutoOrderResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createAutoOrderResponseDescriptor =
    $convert.base64Decode(
        'ChdDcmVhdGVBdXRvT3JkZXJSZXNwb25zZRIjCgVvcmRlchgBIAEoCzINLnBiLkF1dG9PcmRlcl'
        'IFb3JkZXI=');

@$core.Deprecated('Use listAutoOrdersRequestDescriptor instead')
const ListAutoOrdersRequest$json = {
  '1': 'ListAutoOrdersRequest',
  '2': [
    {'1': 'status', '3': 1, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `ListAutoOrdersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listAutoOrdersRequestDescriptor =
    $convert.base64Decode(
        'ChVMaXN0QXV0b09yZGVyc1JlcXVlc3QSFgoGc3RhdHVzGAEgASgJUgZzdGF0dXM=');

@$core.Deprecated('Use listAutoOrdersResponseDescriptor instead')
const ListAutoOrdersResponse$json = {
  '1': 'ListAutoOrdersResponse',
  '2': [
    {
      '1': 'orders',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AutoOrder',
      '10': 'orders'
    },
  ],
};

/// Descriptor for `ListAutoOrdersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listAutoOrdersResponseDescriptor =
    $convert.base64Decode(
        'ChZMaXN0QXV0b09yZGVyc1Jlc3BvbnNlEiUKBm9yZGVycxgBIAMoCzINLnBiLkF1dG9PcmRlcl'
        'IGb3JkZXJz');

@$core.Deprecated('Use cancelAutoOrderRequestDescriptor instead')
const CancelAutoOrderRequest$json = {
  '1': 'CancelAutoOrderRequest',
  '2': [
    {'1': 'order_id', '3': 1, '4': 1, '5': 9, '10': 'orderId'},
  ],
};

/// Descriptor for `CancelAutoOrderRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelAutoOrderRequestDescriptor =
    $convert.base64Decode(
        'ChZDYW5jZWxBdXRvT3JkZXJSZXF1ZXN0EhkKCG9yZGVyX2lkGAEgASgJUgdvcmRlcklk');

@$core.Deprecated('Use cancelAutoOrderResponseDescriptor instead')
const CancelAutoOrderResponse$json = {
  '1': 'CancelAutoOrderResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `CancelAutoOrderResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List cancelAutoOrderResponseDescriptor =
    $convert.base64Decode(
        'ChdDYW5jZWxBdXRvT3JkZXJSZXNwb25zZRIYCgdzdWNjZXNzGAEgASgIUgdzdWNjZXNz');

@$core.Deprecated('Use autoOrderWorkerRunDescriptor instead')
const AutoOrderWorkerRun$json = {
  '1': 'AutoOrderWorkerRun',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'started_at',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'startedAt'
    },
    {
      '1': 'finished_at',
      '3': 3,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'finishedAt'
    },
    {'1': 'evaluated', '3': 4, '4': 1, '5': 5, '10': 'evaluated'},
    {'1': 'fired', '3': 5, '4': 1, '5': 5, '10': 'fired'},
    {'1': 'errors', '3': 6, '4': 1, '5': 5, '10': 'errors'},
    {'1': 'error_msgs', '3': 7, '4': 3, '5': 9, '10': 'errorMsgs'},
    {'1': 'duration_ms', '3': 8, '4': 1, '5': 5, '10': 'durationMs'},
  ],
};

/// Descriptor for `AutoOrderWorkerRun`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List autoOrderWorkerRunDescriptor = $convert.base64Decode(
    'ChJBdXRvT3JkZXJXb3JrZXJSdW4SDgoCaWQYASABKAlSAmlkEjkKCnN0YXJ0ZWRfYXQYAiABKA'
    'syGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUglzdGFydGVkQXQSOwoLZmluaXNoZWRfYXQY'
    'AyABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgpmaW5pc2hlZEF0EhwKCWV2YWx1YX'
    'RlZBgEIAEoBVIJZXZhbHVhdGVkEhQKBWZpcmVkGAUgASgFUgVmaXJlZBIWCgZlcnJvcnMYBiAB'
    'KAVSBmVycm9ycxIdCgplcnJvcl9tc2dzGAcgAygJUgllcnJvck1zZ3MSHwoLZHVyYXRpb25fbX'
    'MYCCABKAVSCmR1cmF0aW9uTXM=');

@$core.Deprecated('Use getAutoOrderWorkerStatusRequestDescriptor instead')
const GetAutoOrderWorkerStatusRequest$json = {
  '1': 'GetAutoOrderWorkerStatusRequest',
  '2': [
    {'1': 'limit', '3': 1, '4': 1, '5': 5, '10': 'limit'},
  ],
};

/// Descriptor for `GetAutoOrderWorkerStatusRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAutoOrderWorkerStatusRequestDescriptor =
    $convert.base64Decode(
        'Ch9HZXRBdXRvT3JkZXJXb3JrZXJTdGF0dXNSZXF1ZXN0EhQKBWxpbWl0GAEgASgFUgVsaW1pdA'
        '==');

@$core.Deprecated('Use getAutoOrderWorkerStatusResponseDescriptor instead')
const GetAutoOrderWorkerStatusResponse$json = {
  '1': 'GetAutoOrderWorkerStatusResponse',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'poll_interval_seconds',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'pollIntervalSeconds'
    },
    {'1': 'batch_size', '3': 3, '4': 1, '5': 5, '10': 'batchSize'},
    {
      '1': 'total_active_orders',
      '3': 4,
      '4': 1,
      '5': 5,
      '10': 'totalActiveOrders'
    },
    {
      '1': 'last_run',
      '3': 5,
      '4': 1,
      '5': 11,
      '6': '.pb.AutoOrderWorkerRun',
      '10': 'lastRun'
    },
    {
      '1': 'recent_runs',
      '3': 6,
      '4': 3,
      '5': 11,
      '6': '.pb.AutoOrderWorkerRun',
      '10': 'recentRuns'
    },
  ],
};

/// Descriptor for `GetAutoOrderWorkerStatusResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getAutoOrderWorkerStatusResponseDescriptor = $convert.base64Decode(
    'CiBHZXRBdXRvT3JkZXJXb3JrZXJTdGF0dXNSZXNwb25zZRIYCgdlbmFibGVkGAEgASgIUgdlbm'
    'FibGVkEjIKFXBvbGxfaW50ZXJ2YWxfc2Vjb25kcxgCIAEoBVITcG9sbEludGVydmFsU2Vjb25k'
    'cxIdCgpiYXRjaF9zaXplGAMgASgFUgliYXRjaFNpemUSLgoTdG90YWxfYWN0aXZlX29yZGVycx'
    'gEIAEoBVIRdG90YWxBY3RpdmVPcmRlcnMSMQoIbGFzdF9ydW4YBSABKAsyFi5wYi5BdXRvT3Jk'
    'ZXJXb3JrZXJSdW5SB2xhc3RSdW4SNwoLcmVjZW50X3J1bnMYBiADKAsyFi5wYi5BdXRvT3JkZX'
    'JXb3JrZXJSdW5SCnJlY2VudFJ1bnM=');

@$core.Deprecated('Use updateAutoOrderWorkerConfigRequestDescriptor instead')
const UpdateAutoOrderWorkerConfigRequest$json = {
  '1': 'UpdateAutoOrderWorkerConfigRequest',
  '2': [
    {'1': 'has_enabled', '3': 1, '4': 1, '5': 8, '10': 'hasEnabled'},
    {'1': 'enabled', '3': 2, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'has_poll_interval_seconds',
      '3': 3,
      '4': 1,
      '5': 8,
      '10': 'hasPollIntervalSeconds'
    },
    {
      '1': 'poll_interval_seconds',
      '3': 4,
      '4': 1,
      '5': 5,
      '10': 'pollIntervalSeconds'
    },
    {'1': 'has_batch_size', '3': 5, '4': 1, '5': 8, '10': 'hasBatchSize'},
    {'1': 'batch_size', '3': 6, '4': 1, '5': 5, '10': 'batchSize'},
  ],
};

/// Descriptor for `UpdateAutoOrderWorkerConfigRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateAutoOrderWorkerConfigRequestDescriptor = $convert.base64Decode(
    'CiJVcGRhdGVBdXRvT3JkZXJXb3JrZXJDb25maWdSZXF1ZXN0Eh8KC2hhc19lbmFibGVkGAEgAS'
    'gIUgpoYXNFbmFibGVkEhgKB2VuYWJsZWQYAiABKAhSB2VuYWJsZWQSOQoZaGFzX3BvbGxfaW50'
    'ZXJ2YWxfc2Vjb25kcxgDIAEoCFIWaGFzUG9sbEludGVydmFsU2Vjb25kcxIyChVwb2xsX2ludG'
    'VydmFsX3NlY29uZHMYBCABKAVSE3BvbGxJbnRlcnZhbFNlY29uZHMSJAoOaGFzX2JhdGNoX3Np'
    'emUYBSABKAhSDGhhc0JhdGNoU2l6ZRIdCgpiYXRjaF9zaXplGAYgASgFUgliYXRjaFNpemU=');

@$core.Deprecated('Use updateAutoOrderWorkerConfigResponseDescriptor instead')
const UpdateAutoOrderWorkerConfigResponse$json = {
  '1': 'UpdateAutoOrderWorkerConfigResponse',
  '2': [
    {'1': 'enabled', '3': 1, '4': 1, '5': 8, '10': 'enabled'},
    {
      '1': 'poll_interval_seconds',
      '3': 2,
      '4': 1,
      '5': 5,
      '10': 'pollIntervalSeconds'
    },
    {'1': 'batch_size', '3': 3, '4': 1, '5': 5, '10': 'batchSize'},
  ],
};

/// Descriptor for `UpdateAutoOrderWorkerConfigResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List updateAutoOrderWorkerConfigResponseDescriptor =
    $convert.base64Decode(
        'CiNVcGRhdGVBdXRvT3JkZXJXb3JrZXJDb25maWdSZXNwb25zZRIYCgdlbmFibGVkGAEgASgIUg'
        'dlbmFibGVkEjIKFXBvbGxfaW50ZXJ2YWxfc2Vjb25kcxgCIAEoBVITcG9sbEludGVydmFsU2Vj'
        'b25kcxIdCgpiYXRjaF9zaXplGAMgASgFUgliYXRjaFNpemU=');

@$core.Deprecated('Use triggerAutoOrderWorkerNowRequestDescriptor instead')
const TriggerAutoOrderWorkerNowRequest$json = {
  '1': 'TriggerAutoOrderWorkerNowRequest',
};

/// Descriptor for `TriggerAutoOrderWorkerNowRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List triggerAutoOrderWorkerNowRequestDescriptor =
    $convert.base64Decode('CiBUcmlnZ2VyQXV0b09yZGVyV29ya2VyTm93UmVxdWVzdA==');

@$core.Deprecated('Use triggerAutoOrderWorkerNowResponseDescriptor instead')
const TriggerAutoOrderWorkerNowResponse$json = {
  '1': 'TriggerAutoOrderWorkerNowResponse',
  '2': [
    {
      '1': 'run',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.AutoOrderWorkerRun',
      '10': 'run'
    },
  ],
};

/// Descriptor for `TriggerAutoOrderWorkerNowResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List triggerAutoOrderWorkerNowResponseDescriptor =
    $convert.base64Decode(
        'CiFUcmlnZ2VyQXV0b09yZGVyV29ya2VyTm93UmVzcG9uc2USKAoDcnVuGAEgASgLMhYucGIuQX'
        'V0b09yZGVyV29ya2VyUnVuUgNydW4=');

@$core.Deprecated('Use adminAutoOrderRecordDescriptor instead')
const AdminAutoOrderRecord$json = {
  '1': 'AdminAutoOrderRecord',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'side', '3': 3, '4': 1, '5': 9, '10': 'side'},
    {'1': 'crypto_id', '3': 4, '4': 1, '5': 9, '10': 'cryptoId'},
    {'1': 'crypto_symbol', '3': 5, '4': 1, '5': 9, '10': 'cryptoSymbol'},
    {'1': 'fiat_currency', '3': 6, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {
      '1': 'trigger_direction',
      '3': 7,
      '4': 1,
      '5': 9,
      '10': 'triggerDirection'
    },
    {'1': 'target_price', '3': 8, '4': 1, '5': 1, '10': 'targetPrice'},
    {'1': 'amount_minor', '3': 9, '4': 1, '5': 3, '10': 'amountMinor'},
    {'1': 'status', '3': 10, '4': 1, '5': 9, '10': 'status'},
    {
      '1': 'swap_transaction_id',
      '3': 11,
      '4': 1,
      '5': 9,
      '10': 'swapTransactionId'
    },
    {'1': 'last_error', '3': 12, '4': 1, '5': 9, '10': 'lastError'},
    {
      '1': 'created_at',
      '3': 13,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'triggered_at',
      '3': 14,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'triggeredAt'
    },
    {
      '1': 'completed_at',
      '3': 15,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'completedAt'
    },
  ],
};

/// Descriptor for `AdminAutoOrderRecord`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminAutoOrderRecordDescriptor = $convert.base64Decode(
    'ChRBZG1pbkF1dG9PcmRlclJlY29yZBIOCgJpZBgBIAEoCVICaWQSFwoHdXNlcl9pZBgCIAEoCV'
    'IGdXNlcklkEhIKBHNpZGUYAyABKAlSBHNpZGUSGwoJY3J5cHRvX2lkGAQgASgJUghjcnlwdG9J'
    'ZBIjCg1jcnlwdG9fc3ltYm9sGAUgASgJUgxjcnlwdG9TeW1ib2wSIwoNZmlhdF9jdXJyZW5jeR'
    'gGIAEoCVIMZmlhdEN1cnJlbmN5EisKEXRyaWdnZXJfZGlyZWN0aW9uGAcgASgJUhB0cmlnZ2Vy'
    'RGlyZWN0aW9uEiEKDHRhcmdldF9wcmljZRgIIAEoAVILdGFyZ2V0UHJpY2USIQoMYW1vdW50X2'
    '1pbm9yGAkgASgDUgthbW91bnRNaW5vchIWCgZzdGF0dXMYCiABKAlSBnN0YXR1cxIuChNzd2Fw'
    'X3RyYW5zYWN0aW9uX2lkGAsgASgJUhFzd2FwVHJhbnNhY3Rpb25JZBIdCgpsYXN0X2Vycm9yGA'
    'wgASgJUglsYXN0RXJyb3ISOQoKY3JlYXRlZF9hdBgNIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5U'
    'aW1lc3RhbXBSCWNyZWF0ZWRBdBI9Cgx0cmlnZ2VyZWRfYXQYDiABKAsyGi5nb29nbGUucHJvdG'
    '9idWYuVGltZXN0YW1wUgt0cmlnZ2VyZWRBdBI9Cgxjb21wbGV0ZWRfYXQYDyABKAsyGi5nb29n'
    'bGUucHJvdG9idWYuVGltZXN0YW1wUgtjb21wbGV0ZWRBdA==');

@$core.Deprecated('Use adminListAutoOrdersRequestDescriptor instead')
const AdminListAutoOrdersRequest$json = {
  '1': 'AdminListAutoOrdersRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'symbol', '3': 2, '4': 1, '5': 9, '10': 'symbol'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
    {'1': 'page', '3': 4, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 5, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListAutoOrdersRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListAutoOrdersRequestDescriptor =
    $convert.base64Decode(
        'ChpBZG1pbkxpc3RBdXRvT3JkZXJzUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSFg'
        'oGc3ltYm9sGAIgASgJUgZzeW1ib2wSFgoGc3RhdHVzGAMgASgJUgZzdGF0dXMSEgoEcGFnZRgE'
        'IAEoBVIEcGFnZRIZCghwZXJfcGFnZRgFIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use adminListAutoOrdersResponseDescriptor instead')
const AdminListAutoOrdersResponse$json = {
  '1': 'AdminListAutoOrdersResponse',
  '2': [
    {
      '1': 'orders',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminAutoOrderRecord',
      '10': 'orders'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListAutoOrdersResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListAutoOrdersResponseDescriptor =
    $convert.base64Decode(
        'ChtBZG1pbkxpc3RBdXRvT3JkZXJzUmVzcG9uc2USMAoGb3JkZXJzGAEgAygLMhgucGIuQWRtaW'
        '5BdXRvT3JkZXJSZWNvcmRSBm9yZGVycxIUCgV0b3RhbBgCIAEoBVIFdG90YWwSEgoEcGFnZRgD'
        'IAEoBVIEcGFnZRIZCghwZXJfcGFnZRgEIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use adminCancelAutoOrderRequestDescriptor instead')
const AdminCancelAutoOrderRequest$json = {
  '1': 'AdminCancelAutoOrderRequest',
  '2': [
    {'1': 'order_id', '3': 1, '4': 1, '5': 9, '10': 'orderId'},
  ],
};

/// Descriptor for `AdminCancelAutoOrderRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminCancelAutoOrderRequestDescriptor =
    $convert.base64Decode(
        'ChtBZG1pbkNhbmNlbEF1dG9PcmRlclJlcXVlc3QSGQoIb3JkZXJfaWQYASABKAlSB29yZGVySW'
        'Q=');

@$core.Deprecated('Use adminCancelAutoOrderResponseDescriptor instead')
const AdminCancelAutoOrderResponse$json = {
  '1': 'AdminCancelAutoOrderResponse',
  '2': [
    {
      '1': 'order',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.AdminAutoOrderRecord',
      '10': 'order'
    },
  ],
};

/// Descriptor for `AdminCancelAutoOrderResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminCancelAutoOrderResponseDescriptor =
    $convert.base64Decode(
        'ChxBZG1pbkNhbmNlbEF1dG9PcmRlclJlc3BvbnNlEi4KBW9yZGVyGAEgASgLMhgucGIuQWRtaW'
        '5BdXRvT3JkZXJSZWNvcmRSBW9yZGVy');

@$core.Deprecated('Use adminWatchlistRecordDescriptor instead')
const AdminWatchlistRecord$json = {
  '1': 'AdminWatchlistRecord',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'user_id', '3': 2, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'name', '3': 3, '4': 1, '5': 9, '10': 'name'},
    {'1': 'description', '3': 4, '4': 1, '5': 9, '10': 'description'},
    {'1': 'item_count', '3': 5, '4': 1, '5': 5, '10': 'itemCount'},
    {'1': 'created_at', '3': 6, '4': 1, '5': 9, '10': 'createdAt'},
    {'1': 'updated_at', '3': 7, '4': 1, '5': 9, '10': 'updatedAt'},
  ],
};

/// Descriptor for `AdminWatchlistRecord`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminWatchlistRecordDescriptor = $convert.base64Decode(
    'ChRBZG1pbldhdGNobGlzdFJlY29yZBIOCgJpZBgBIAEoCVICaWQSFwoHdXNlcl9pZBgCIAEoCV'
    'IGdXNlcklkEhIKBG5hbWUYAyABKAlSBG5hbWUSIAoLZGVzY3JpcHRpb24YBCABKAlSC2Rlc2Ny'
    'aXB0aW9uEh0KCml0ZW1fY291bnQYBSABKAVSCWl0ZW1Db3VudBIdCgpjcmVhdGVkX2F0GAYgAS'
    'gJUgljcmVhdGVkQXQSHQoKdXBkYXRlZF9hdBgHIAEoCVIJdXBkYXRlZEF0');

@$core.Deprecated('Use adminListWatchlistsRequestDescriptor instead')
const AdminListWatchlistsRequest$json = {
  '1': 'AdminListWatchlistsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'page', '3': 2, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 3, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListWatchlistsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListWatchlistsRequestDescriptor =
    $convert.base64Decode(
        'ChpBZG1pbkxpc3RXYXRjaGxpc3RzUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSEg'
        'oEcGFnZRgCIAEoBVIEcGFnZRIZCghwZXJfcGFnZRgDIAEoBVIHcGVyUGFnZQ==');

@$core.Deprecated('Use adminListWatchlistsResponseDescriptor instead')
const AdminListWatchlistsResponse$json = {
  '1': 'AdminListWatchlistsResponse',
  '2': [
    {
      '1': 'watchlists',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.AdminWatchlistRecord',
      '10': 'watchlists'
    },
    {'1': 'total', '3': 2, '4': 1, '5': 5, '10': 'total'},
    {'1': 'page', '3': 3, '4': 1, '5': 5, '10': 'page'},
    {'1': 'per_page', '3': 4, '4': 1, '5': 5, '10': 'perPage'},
  ],
};

/// Descriptor for `AdminListWatchlistsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListWatchlistsResponseDescriptor =
    $convert.base64Decode(
        'ChtBZG1pbkxpc3RXYXRjaGxpc3RzUmVzcG9uc2USOAoKd2F0Y2hsaXN0cxgBIAMoCzIYLnBiLk'
        'FkbWluV2F0Y2hsaXN0UmVjb3JkUgp3YXRjaGxpc3RzEhQKBXRvdGFsGAIgASgFUgV0b3RhbBIS'
        'CgRwYWdlGAMgASgFUgRwYWdlEhkKCHBlcl9wYWdlGAQgASgFUgdwZXJQYWdl');

@$core.Deprecated('Use learnLessonDescriptor instead')
const LearnLesson$json = {
  '1': 'LearnLesson',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'category', '3': 2, '4': 1, '5': 9, '10': 'category'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'body_md', '3': 4, '4': 1, '5': 9, '10': 'bodyMd'},
    {'1': 'duration_min', '3': 5, '4': 1, '5': 5, '10': 'durationMin'},
    {'1': 'difficulty', '3': 6, '4': 1, '5': 9, '10': 'difficulty'},
    {'1': 'icon_name', '3': 7, '4': 1, '5': 9, '10': 'iconName'},
    {'1': 'position', '3': 8, '4': 1, '5': 5, '10': 'position'},
    {'1': 'is_published', '3': 9, '4': 1, '5': 8, '10': 'isPublished'},
    {
      '1': 'created_at',
      '3': 10,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'updated_at',
      '3': 11,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'updatedAt'
    },
  ],
};

/// Descriptor for `LearnLesson`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List learnLessonDescriptor = $convert.base64Decode(
    'CgtMZWFybkxlc3NvbhIOCgJpZBgBIAEoCVICaWQSGgoIY2F0ZWdvcnkYAiABKAlSCGNhdGVnb3'
    'J5EhQKBXRpdGxlGAMgASgJUgV0aXRsZRIXCgdib2R5X21kGAQgASgJUgZib2R5TWQSIQoMZHVy'
    'YXRpb25fbWluGAUgASgFUgtkdXJhdGlvbk1pbhIeCgpkaWZmaWN1bHR5GAYgASgJUgpkaWZmaW'
    'N1bHR5EhsKCWljb25fbmFtZRgHIAEoCVIIaWNvbk5hbWUSGgoIcG9zaXRpb24YCCABKAVSCHBv'
    'c2l0aW9uEiEKDGlzX3B1Ymxpc2hlZBgJIAEoCFILaXNQdWJsaXNoZWQSOQoKY3JlYXRlZF9hdB'
    'gKIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCWNyZWF0ZWRBdBI5Cgp1cGRhdGVk'
    'X2F0GAsgASgLMhouZ29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcFIJdXBkYXRlZEF0');

@$core.Deprecated('Use getLearnLessonsRequestDescriptor instead')
const GetLearnLessonsRequest$json = {
  '1': 'GetLearnLessonsRequest',
  '2': [
    {'1': 'category', '3': 1, '4': 1, '5': 9, '10': 'category'},
  ],
};

/// Descriptor for `GetLearnLessonsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getLearnLessonsRequestDescriptor =
    $convert.base64Decode(
        'ChZHZXRMZWFybkxlc3NvbnNSZXF1ZXN0EhoKCGNhdGVnb3J5GAEgASgJUghjYXRlZ29yeQ==');

@$core.Deprecated('Use getLearnLessonsResponseDescriptor instead')
const GetLearnLessonsResponse$json = {
  '1': 'GetLearnLessonsResponse',
  '2': [
    {
      '1': 'lessons',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.LearnLesson',
      '10': 'lessons'
    },
  ],
};

/// Descriptor for `GetLearnLessonsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getLearnLessonsResponseDescriptor =
    $convert.base64Decode(
        'ChdHZXRMZWFybkxlc3NvbnNSZXNwb25zZRIpCgdsZXNzb25zGAEgAygLMg8ucGIuTGVhcm5MZX'
        'Nzb25SB2xlc3NvbnM=');

@$core.Deprecated('Use adminListLearnLessonsRequestDescriptor instead')
const AdminListLearnLessonsRequest$json = {
  '1': 'AdminListLearnLessonsRequest',
  '2': [
    {'1': 'category', '3': 1, '4': 1, '5': 9, '10': 'category'},
    {
      '1': 'include_unpublished',
      '3': 2,
      '4': 1,
      '5': 8,
      '10': 'includeUnpublished'
    },
  ],
};

/// Descriptor for `AdminListLearnLessonsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListLearnLessonsRequestDescriptor =
    $convert.base64Decode(
        'ChxBZG1pbkxpc3RMZWFybkxlc3NvbnNSZXF1ZXN0EhoKCGNhdGVnb3J5GAEgASgJUghjYXRlZ2'
        '9yeRIvChNpbmNsdWRlX3VucHVibGlzaGVkGAIgASgIUhJpbmNsdWRlVW5wdWJsaXNoZWQ=');

@$core.Deprecated('Use adminListLearnLessonsResponseDescriptor instead')
const AdminListLearnLessonsResponse$json = {
  '1': 'AdminListLearnLessonsResponse',
  '2': [
    {
      '1': 'lessons',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.LearnLesson',
      '10': 'lessons'
    },
  ],
};

/// Descriptor for `AdminListLearnLessonsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminListLearnLessonsResponseDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pbkxpc3RMZWFybkxlc3NvbnNSZXNwb25zZRIpCgdsZXNzb25zGAEgAygLMg8ucGIuTG'
        'Vhcm5MZXNzb25SB2xlc3NvbnM=');

@$core.Deprecated('Use adminUpsertLearnLessonRequestDescriptor instead')
const AdminUpsertLearnLessonRequest$json = {
  '1': 'AdminUpsertLearnLessonRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {'1': 'category', '3': 2, '4': 1, '5': 9, '10': 'category'},
    {'1': 'title', '3': 3, '4': 1, '5': 9, '10': 'title'},
    {'1': 'body_md', '3': 4, '4': 1, '5': 9, '10': 'bodyMd'},
    {'1': 'duration_min', '3': 5, '4': 1, '5': 5, '10': 'durationMin'},
    {'1': 'difficulty', '3': 6, '4': 1, '5': 9, '10': 'difficulty'},
    {'1': 'icon_name', '3': 7, '4': 1, '5': 9, '10': 'iconName'},
    {'1': 'position', '3': 8, '4': 1, '5': 5, '10': 'position'},
    {'1': 'is_published', '3': 9, '4': 1, '5': 8, '10': 'isPublished'},
  ],
};

/// Descriptor for `AdminUpsertLearnLessonRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminUpsertLearnLessonRequestDescriptor = $convert.base64Decode(
    'Ch1BZG1pblVwc2VydExlYXJuTGVzc29uUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQSGgoIY2F0ZW'
    'dvcnkYAiABKAlSCGNhdGVnb3J5EhQKBXRpdGxlGAMgASgJUgV0aXRsZRIXCgdib2R5X21kGAQg'
    'ASgJUgZib2R5TWQSIQoMZHVyYXRpb25fbWluGAUgASgFUgtkdXJhdGlvbk1pbhIeCgpkaWZmaW'
    'N1bHR5GAYgASgJUgpkaWZmaWN1bHR5EhsKCWljb25fbmFtZRgHIAEoCVIIaWNvbk5hbWUSGgoI'
    'cG9zaXRpb24YCCABKAVSCHBvc2l0aW9uEiEKDGlzX3B1Ymxpc2hlZBgJIAEoCFILaXNQdWJsaX'
    'NoZWQ=');

@$core.Deprecated('Use adminUpsertLearnLessonResponseDescriptor instead')
const AdminUpsertLearnLessonResponse$json = {
  '1': 'AdminUpsertLearnLessonResponse',
  '2': [
    {
      '1': 'lesson',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.LearnLesson',
      '10': 'lesson'
    },
  ],
};

/// Descriptor for `AdminUpsertLearnLessonResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminUpsertLearnLessonResponseDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pblVwc2VydExlYXJuTGVzc29uUmVzcG9uc2USJwoGbGVzc29uGAEgASgLMg8ucGIuTG'
        'Vhcm5MZXNzb25SBmxlc3Nvbg==');

@$core.Deprecated('Use adminDeleteLearnLessonRequestDescriptor instead')
const AdminDeleteLearnLessonRequest$json = {
  '1': 'AdminDeleteLearnLessonRequest',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
  ],
};

/// Descriptor for `AdminDeleteLearnLessonRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminDeleteLearnLessonRequestDescriptor =
    $convert.base64Decode(
        'Ch1BZG1pbkRlbGV0ZUxlYXJuTGVzc29uUmVxdWVzdBIOCgJpZBgBIAEoCVICaWQ=');

@$core.Deprecated('Use adminDeleteLearnLessonResponseDescriptor instead')
const AdminDeleteLearnLessonResponse$json = {
  '1': 'AdminDeleteLearnLessonResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `AdminDeleteLearnLessonResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List adminDeleteLearnLessonResponseDescriptor =
    $convert.base64Decode(
        'Ch5BZG1pbkRlbGV0ZUxlYXJuTGVzc29uUmVzcG9uc2USGAoHc3VjY2VzcxgBIAEoCFIHc3VjY2'
        'Vzcw==');

@$core.Deprecated('Use createFundedPaymentRequestDescriptor instead')
const CreateFundedPaymentRequest$json = {
  '1': 'CreateFundedPaymentRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'account_id', '3': 2, '4': 1, '5': 9, '10': 'accountId'},
    {'1': 'service', '3': 3, '4': 1, '5': 9, '10': 'service'},
    {
      '1': 'payment_reference',
      '3': 4,
      '4': 1,
      '5': 9,
      '10': 'paymentReference'
    },
    {'1': 'currency', '3': 5, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'required_minor', '3': 6, '4': 1, '5': 3, '10': 'requiredMinor'},
    {'1': 'asset', '3': 7, '4': 1, '5': 9, '10': 'asset'},
    {'1': 'idempotency_key', '3': 8, '4': 1, '5': 9, '10': 'idempotencyKey'},
  ],
};

/// Descriptor for `CreateFundedPaymentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createFundedPaymentRequestDescriptor = $convert.base64Decode(
    'ChpDcmVhdGVGdW5kZWRQYXltZW50UmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSHQ'
    'oKYWNjb3VudF9pZBgCIAEoCVIJYWNjb3VudElkEhgKB3NlcnZpY2UYAyABKAlSB3NlcnZpY2US'
    'KwoRcGF5bWVudF9yZWZlcmVuY2UYBCABKAlSEHBheW1lbnRSZWZlcmVuY2USGgoIY3VycmVuY3'
    'kYBSABKAlSCGN1cnJlbmN5EiUKDnJlcXVpcmVkX21pbm9yGAYgASgDUg1yZXF1aXJlZE1pbm9y'
    'EhQKBWFzc2V0GAcgASgJUgVhc3NldBInCg9pZGVtcG90ZW5jeV9rZXkYCCABKAlSDmlkZW1wb3'
    'RlbmN5S2V5');

@$core.Deprecated('Use createFundedPaymentResponseDescriptor instead')
const CreateFundedPaymentResponse$json = {
  '1': 'CreateFundedPaymentResponse',
  '2': [
    {'1': 'funded_payment_id', '3': 1, '4': 1, '5': 9, '10': 'fundedPaymentId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
    {'1': 'shortfall_minor', '3': 3, '4': 1, '5': 3, '10': 'shortfallMinor'},
    {
      '1': 'quoted_target_minor',
      '3': 4,
      '4': 1,
      '5': 3,
      '10': 'quotedTargetMinor'
    },
    {
      '1': 'swap_transaction_id',
      '3': 5,
      '4': 1,
      '5': 9,
      '10': 'swapTransactionId'
    },
    {'1': 'already_exists', '3': 6, '4': 1, '5': 8, '10': 'alreadyExists'},
  ],
};

/// Descriptor for `CreateFundedPaymentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List createFundedPaymentResponseDescriptor = $convert.base64Decode(
    'ChtDcmVhdGVGdW5kZWRQYXltZW50UmVzcG9uc2USKgoRZnVuZGVkX3BheW1lbnRfaWQYASABKA'
    'lSD2Z1bmRlZFBheW1lbnRJZBIWCgZzdGF0dXMYAiABKAlSBnN0YXR1cxInCg9zaG9ydGZhbGxf'
    'bWlub3IYAyABKANSDnNob3J0ZmFsbE1pbm9yEi4KE3F1b3RlZF90YXJnZXRfbWlub3IYBCABKA'
    'NSEXF1b3RlZFRhcmdldE1pbm9yEi4KE3N3YXBfdHJhbnNhY3Rpb25faWQYBSABKAlSEXN3YXBU'
    'cmFuc2FjdGlvbklkEiUKDmFscmVhZHlfZXhpc3RzGAYgASgIUg1hbHJlYWR5RXhpc3Rz');

@$core.Deprecated('Use getFundedPaymentRequestDescriptor instead')
const GetFundedPaymentRequest$json = {
  '1': 'GetFundedPaymentRequest',
  '2': [
    {'1': 'funded_payment_id', '3': 1, '4': 1, '5': 9, '10': 'fundedPaymentId'},
  ],
};

/// Descriptor for `GetFundedPaymentRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFundedPaymentRequestDescriptor =
    $convert.base64Decode(
        'ChdHZXRGdW5kZWRQYXltZW50UmVxdWVzdBIqChFmdW5kZWRfcGF5bWVudF9pZBgBIAEoCVIPZn'
        'VuZGVkUGF5bWVudElk');

@$core.Deprecated('Use getFundedPaymentResponseDescriptor instead')
const GetFundedPaymentResponse$json = {
  '1': 'GetFundedPaymentResponse',
  '2': [
    {'1': 'funded_payment_id', '3': 1, '4': 1, '5': 9, '10': 'fundedPaymentId'},
    {'1': 'status', '3': 2, '4': 1, '5': 9, '10': 'status'},
    {'1': 'required_minor', '3': 3, '4': 1, '5': 3, '10': 'requiredMinor'},
    {'1': 'credited_minor', '3': 4, '4': 1, '5': 3, '10': 'creditedMinor'},
    {'1': 'asset', '3': 5, '4': 1, '5': 9, '10': 'asset'},
    {'1': 'reason', '3': 6, '4': 1, '5': 9, '10': 'reason'},
    {'1': 'terminal', '3': 7, '4': 1, '5': 8, '10': 'terminal'},
  ],
};

/// Descriptor for `GetFundedPaymentResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getFundedPaymentResponseDescriptor = $convert.base64Decode(
    'ChhHZXRGdW5kZWRQYXltZW50UmVzcG9uc2USKgoRZnVuZGVkX3BheW1lbnRfaWQYASABKAlSD2'
    'Z1bmRlZFBheW1lbnRJZBIWCgZzdGF0dXMYAiABKAlSBnN0YXR1cxIlCg5yZXF1aXJlZF9taW5v'
    'chgDIAEoA1INcmVxdWlyZWRNaW5vchIlCg5jcmVkaXRlZF9taW5vchgEIAEoA1INY3JlZGl0ZW'
    'RNaW5vchIUCgVhc3NldBgFIAEoCVIFYXNzZXQSFgoGcmVhc29uGAYgASgJUgZyZWFzb24SGgoI'
    'dGVybWluYWwYByABKAhSCHRlcm1pbmFs');

@$core.Deprecated('Use listPayableAssetsRequestDescriptor instead')
const ListPayableAssetsRequest$json = {
  '1': 'ListPayableAssetsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
  ],
};

/// Descriptor for `ListPayableAssetsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPayableAssetsRequestDescriptor =
    $convert.base64Decode(
        'ChhMaXN0UGF5YWJsZUFzc2V0c1JlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklkEhoKCG'
        'N1cnJlbmN5GAIgASgJUghjdXJyZW5jeQ==');

@$core.Deprecated('Use payableAssetDescriptor instead')
const PayableAsset$json = {
  '1': 'PayableAsset',
  '2': [
    {'1': 'symbol', '3': 1, '4': 1, '5': 9, '10': 'symbol'},
    {'1': 'name', '3': 2, '4': 1, '5': 9, '10': 'name'},
    {'1': 'balance', '3': 3, '4': 1, '5': 9, '10': 'balance'},
    {'1': 'fiat_value_minor', '3': 4, '4': 1, '5': 3, '10': 'fiatValueMinor'},
    {'1': 'is_stablecoin', '3': 5, '4': 1, '5': 8, '10': 'isStablecoin'},
  ],
};

/// Descriptor for `PayableAsset`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List payableAssetDescriptor = $convert.base64Decode(
    'CgxQYXlhYmxlQXNzZXQSFgoGc3ltYm9sGAEgASgJUgZzeW1ib2wSEgoEbmFtZRgCIAEoCVIEbm'
    'FtZRIYCgdiYWxhbmNlGAMgASgJUgdiYWxhbmNlEigKEGZpYXRfdmFsdWVfbWlub3IYBCABKANS'
    'DmZpYXRWYWx1ZU1pbm9yEiMKDWlzX3N0YWJsZWNvaW4YBSABKAhSDGlzU3RhYmxlY29pbg==');

@$core.Deprecated('Use listPayableAssetsResponseDescriptor instead')
const ListPayableAssetsResponse$json = {
  '1': 'ListPayableAssetsResponse',
  '2': [
    {
      '1': 'assets',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.PayableAsset',
      '10': 'assets'
    },
    {'1': 'asset_mode', '3': 2, '4': 1, '5': 9, '10': 'assetMode'},
  ],
};

/// Descriptor for `ListPayableAssetsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listPayableAssetsResponseDescriptor =
    $convert.base64Decode(
        'ChlMaXN0UGF5YWJsZUFzc2V0c1Jlc3BvbnNlEigKBmFzc2V0cxgBIAMoCzIQLnBiLlBheWFibG'
        'VBc3NldFIGYXNzZXRzEh0KCmFzc2V0X21vZGUYAiABKAlSCWFzc2V0TW9kZQ==');

@$core.Deprecated('Use depositRoutingPrefDescriptor instead')
const DepositRoutingPref$json = {
  '1': 'DepositRoutingPref',
  '2': [
    {'1': 'currency', '3': 1, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'mode', '3': 2, '4': 1, '5': 9, '10': 'mode'},
    {'1': 'destination_kind', '3': 3, '4': 1, '5': 9, '10': 'destinationKind'},
    {'1': 'linked_account_id', '3': 4, '4': 1, '5': 9, '10': 'linkedAccountId'},
    {'1': 'bank_code', '3': 5, '4': 1, '5': 9, '10': 'bankCode'},
    {'1': 'account_number', '3': 6, '4': 1, '5': 9, '10': 'accountNumber'},
    {'1': 'account_name', '3': 7, '4': 1, '5': 9, '10': 'accountName'},
    {
      '1': 'authorised_at',
      '3': 8,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'authorisedAt'
    },
    {
      '1': 'updated_at',
      '3': 9,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'updatedAt'
    },
  ],
};

/// Descriptor for `DepositRoutingPref`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List depositRoutingPrefDescriptor = $convert.base64Decode(
    'ChJEZXBvc2l0Um91dGluZ1ByZWYSGgoIY3VycmVuY3kYASABKAlSCGN1cnJlbmN5EhIKBG1vZG'
    'UYAiABKAlSBG1vZGUSKQoQZGVzdGluYXRpb25fa2luZBgDIAEoCVIPZGVzdGluYXRpb25LaW5k'
    'EioKEWxpbmtlZF9hY2NvdW50X2lkGAQgASgJUg9saW5rZWRBY2NvdW50SWQSGwoJYmFua19jb2'
    'RlGAUgASgJUghiYW5rQ29kZRIlCg5hY2NvdW50X251bWJlchgGIAEoCVINYWNjb3VudE51bWJl'
    'chIhCgxhY2NvdW50X25hbWUYByABKAlSC2FjY291bnROYW1lEj8KDWF1dGhvcmlzZWRfYXQYCC'
    'ABKAsyGi5nb29nbGUucHJvdG9idWYuVGltZXN0YW1wUgxhdXRob3Jpc2VkQXQSOQoKdXBkYXRl'
    'ZF9hdBgJIAEoCzIaLmdvb2dsZS5wcm90b2J1Zi5UaW1lc3RhbXBSCXVwZGF0ZWRBdA==');

@$core.Deprecated('Use depositRoutingPolicyDescriptor instead')
const DepositRoutingPolicy$json = {
  '1': 'DepositRoutingPolicy',
  '2': [
    {
      '1': 'routing_available',
      '3': 1,
      '4': 1,
      '5': 8,
      '10': 'routingAvailable'
    },
    {'1': 'asset_mode', '3': 2, '4': 1, '5': 9, '10': 'assetMode'},
    {'1': 'selected_assets', '3': 3, '4': 3, '5': 9, '10': 'selectedAssets'},
    {'1': 'min_fiat_minor', '3': 4, '4': 1, '5': 3, '10': 'minFiatMinor'},
    {'1': 'max_fiat_minor', '3': 5, '4': 1, '5': 3, '10': 'maxFiatMinor'},
    {'1': 'daily_cap_minor', '3': 6, '4': 1, '5': 3, '10': 'dailyCapMinor'},
    {
      '1': 'routed_today_minor',
      '3': 7,
      '4': 1,
      '5': 3,
      '10': 'routedTodayMinor'
    },
    {
      '1': 'allow_unlinked_nuban',
      '3': 8,
      '4': 1,
      '5': 8,
      '10': 'allowUnlinkedNuban'
    },
    {'1': 'fiat_currency', '3': 9, '4': 1, '5': 9, '10': 'fiatCurrency'},
  ],
};

/// Descriptor for `DepositRoutingPolicy`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List depositRoutingPolicyDescriptor = $convert.base64Decode(
    'ChREZXBvc2l0Um91dGluZ1BvbGljeRIrChFyb3V0aW5nX2F2YWlsYWJsZRgBIAEoCFIQcm91dG'
    'luZ0F2YWlsYWJsZRIdCgphc3NldF9tb2RlGAIgASgJUglhc3NldE1vZGUSJwoPc2VsZWN0ZWRf'
    'YXNzZXRzGAMgAygJUg5zZWxlY3RlZEFzc2V0cxIkCg5taW5fZmlhdF9taW5vchgEIAEoA1IMbW'
    'luRmlhdE1pbm9yEiQKDm1heF9maWF0X21pbm9yGAUgASgDUgxtYXhGaWF0TWlub3ISJgoPZGFp'
    'bHlfY2FwX21pbm9yGAYgASgDUg1kYWlseUNhcE1pbm9yEiwKEnJvdXRlZF90b2RheV9taW5vch'
    'gHIAEoA1IQcm91dGVkVG9kYXlNaW5vchIwChRhbGxvd191bmxpbmtlZF9udWJhbhgIIAEoCFIS'
    'YWxsb3dVbmxpbmtlZE51YmFuEiMKDWZpYXRfY3VycmVuY3kYCSABKAlSDGZpYXRDdXJyZW5jeQ'
    '==');

@$core.Deprecated('Use getDepositRoutingRequestDescriptor instead')
const GetDepositRoutingRequest$json = {
  '1': 'GetDepositRoutingRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
  ],
};

/// Descriptor for `GetDepositRoutingRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDepositRoutingRequestDescriptor =
    $convert.base64Decode(
        'ChhHZXREZXBvc2l0Um91dGluZ1JlcXVlc3QSFwoHdXNlcl9pZBgBIAEoCVIGdXNlcklk');

@$core.Deprecated('Use getDepositRoutingResponseDescriptor instead')
const GetDepositRoutingResponse$json = {
  '1': 'GetDepositRoutingResponse',
  '2': [
    {
      '1': 'policy',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.DepositRoutingPolicy',
      '10': 'policy'
    },
    {
      '1': 'default_pref',
      '3': 2,
      '4': 1,
      '5': 11,
      '6': '.pb.DepositRoutingPref',
      '10': 'defaultPref'
    },
    {
      '1': 'asset_prefs',
      '3': 3,
      '4': 3,
      '5': 11,
      '6': '.pb.DepositRoutingPref',
      '10': 'assetPrefs'
    },
  ],
};

/// Descriptor for `GetDepositRoutingResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List getDepositRoutingResponseDescriptor = $convert.base64Decode(
    'ChlHZXREZXBvc2l0Um91dGluZ1Jlc3BvbnNlEjAKBnBvbGljeRgBIAEoCzIYLnBiLkRlcG9zaX'
    'RSb3V0aW5nUG9saWN5UgZwb2xpY3kSOQoMZGVmYXVsdF9wcmVmGAIgASgLMhYucGIuRGVwb3Np'
    'dFJvdXRpbmdQcmVmUgtkZWZhdWx0UHJlZhI3Cgthc3NldF9wcmVmcxgDIAMoCzIWLnBiLkRlcG'
    '9zaXRSb3V0aW5nUHJlZlIKYXNzZXRQcmVmcw==');

@$core.Deprecated('Use setDepositRoutingPrefRequestDescriptor instead')
const SetDepositRoutingPrefRequest$json = {
  '1': 'SetDepositRoutingPrefRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'mode', '3': 3, '4': 1, '5': 9, '10': 'mode'},
    {'1': 'destination_kind', '3': 4, '4': 1, '5': 9, '10': 'destinationKind'},
    {'1': 'linked_account_id', '3': 5, '4': 1, '5': 9, '10': 'linkedAccountId'},
    {'1': 'bank_code', '3': 6, '4': 1, '5': 9, '10': 'bankCode'},
    {'1': 'account_number', '3': 7, '4': 1, '5': 9, '10': 'accountNumber'},
    {'1': 'account_name', '3': 8, '4': 1, '5': 9, '10': 'accountName'},
    {'1': 'transaction_pin', '3': 9, '4': 1, '5': 9, '10': 'transactionPin'},
    {'1': 'idempotency_key', '3': 10, '4': 1, '5': 9, '10': 'idempotencyKey'},
  ],
};

/// Descriptor for `SetDepositRoutingPrefRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDepositRoutingPrefRequestDescriptor = $convert.base64Decode(
    'ChxTZXREZXBvc2l0Um91dGluZ1ByZWZSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZXJJZB'
    'IaCghjdXJyZW5jeRgCIAEoCVIIY3VycmVuY3kSEgoEbW9kZRgDIAEoCVIEbW9kZRIpChBkZXN0'
    'aW5hdGlvbl9raW5kGAQgASgJUg9kZXN0aW5hdGlvbktpbmQSKgoRbGlua2VkX2FjY291bnRfaW'
    'QYBSABKAlSD2xpbmtlZEFjY291bnRJZBIbCgliYW5rX2NvZGUYBiABKAlSCGJhbmtDb2RlEiUK'
    'DmFjY291bnRfbnVtYmVyGAcgASgJUg1hY2NvdW50TnVtYmVyEiEKDGFjY291bnRfbmFtZRgIIA'
    'EoCVILYWNjb3VudE5hbWUSJwoPdHJhbnNhY3Rpb25fcGluGAkgASgJUg50cmFuc2FjdGlvblBp'
    'bhInCg9pZGVtcG90ZW5jeV9rZXkYCiABKAlSDmlkZW1wb3RlbmN5S2V5');

@$core.Deprecated('Use setDepositRoutingPrefResponseDescriptor instead')
const SetDepositRoutingPrefResponse$json = {
  '1': 'SetDepositRoutingPrefResponse',
  '2': [
    {
      '1': 'pref',
      '3': 1,
      '4': 1,
      '5': 11,
      '6': '.pb.DepositRoutingPref',
      '10': 'pref'
    },
  ],
};

/// Descriptor for `SetDepositRoutingPrefResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List setDepositRoutingPrefResponseDescriptor =
    $convert.base64Decode(
        'Ch1TZXREZXBvc2l0Um91dGluZ1ByZWZSZXNwb25zZRIqCgRwcmVmGAEgASgLMhYucGIuRGVwb3'
        'NpdFJvdXRpbmdQcmVmUgRwcmVm');

@$core.Deprecated('Use deleteDepositRoutingPrefRequestDescriptor instead')
const DeleteDepositRoutingPrefRequest$json = {
  '1': 'DeleteDepositRoutingPrefRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'currency', '3': 2, '4': 1, '5': 9, '10': 'currency'},
  ],
};

/// Descriptor for `DeleteDepositRoutingPrefRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteDepositRoutingPrefRequestDescriptor =
    $convert.base64Decode(
        'Ch9EZWxldGVEZXBvc2l0Um91dGluZ1ByZWZSZXF1ZXN0EhcKB3VzZXJfaWQYASABKAlSBnVzZX'
        'JJZBIaCghjdXJyZW5jeRgCIAEoCVIIY3VycmVuY3k=');

@$core.Deprecated('Use deleteDepositRoutingPrefResponseDescriptor instead')
const DeleteDepositRoutingPrefResponse$json = {
  '1': 'DeleteDepositRoutingPrefResponse',
  '2': [
    {'1': 'success', '3': 1, '4': 1, '5': 8, '10': 'success'},
  ],
};

/// Descriptor for `DeleteDepositRoutingPrefResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List deleteDepositRoutingPrefResponseDescriptor =
    $convert.base64Decode(
        'CiBEZWxldGVEZXBvc2l0Um91dGluZ1ByZWZSZXNwb25zZRIYCgdzdWNjZXNzGAEgASgIUgdzdW'
        'NjZXNz');

@$core.Deprecated('Use depositRoutingDescriptor instead')
const DepositRouting$json = {
  '1': 'DepositRouting',
  '2': [
    {'1': 'id', '3': 1, '4': 1, '5': 9, '10': 'id'},
    {
      '1': 'deposit_reference',
      '3': 2,
      '4': 1,
      '5': 9,
      '10': 'depositReference'
    },
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
    {'1': 'currency', '3': 4, '4': 1, '5': 9, '10': 'currency'},
    {'1': 'deposit_amount', '3': 5, '4': 1, '5': 9, '10': 'depositAmount'},
    {'1': 'fiat_currency', '3': 6, '4': 1, '5': 9, '10': 'fiatCurrency'},
    {'1': 'proceeds_minor', '3': 7, '4': 1, '5': 3, '10': 'proceedsMinor'},
    {'1': 'fee_minor', '3': 8, '4': 1, '5': 3, '10': 'feeMinor'},
    {'1': 'payout_minor', '3': 9, '4': 1, '5': 3, '10': 'payoutMinor'},
    {'1': 'destination_kind', '3': 10, '4': 1, '5': 9, '10': 'destinationKind'},
    {'1': 'bank_code', '3': 11, '4': 1, '5': 9, '10': 'bankCode'},
    {'1': 'account_number', '3': 12, '4': 1, '5': 9, '10': 'accountNumber'},
    {'1': 'account_name', '3': 13, '4': 1, '5': 9, '10': 'accountName'},
    {
      '1': 'withdrawal_reference',
      '3': 14,
      '4': 1,
      '5': 9,
      '10': 'withdrawalReference'
    },
    {'1': 'reason', '3': 15, '4': 1, '5': 9, '10': 'reason'},
    {
      '1': 'created_at',
      '3': 16,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'createdAt'
    },
    {
      '1': 'sold_at',
      '3': 17,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'soldAt'
    },
    {
      '1': 'completed_at',
      '3': 18,
      '4': 1,
      '5': 11,
      '6': '.google.protobuf.Timestamp',
      '10': 'completedAt'
    },
    {'1': 'terminal', '3': 19, '4': 1, '5': 8, '10': 'terminal'},
    {'1': 'mode', '3': 20, '4': 1, '5': 9, '10': 'mode'},
  ],
};

/// Descriptor for `DepositRouting`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List depositRoutingDescriptor = $convert.base64Decode(
    'Cg5EZXBvc2l0Um91dGluZxIOCgJpZBgBIAEoCVICaWQSKwoRZGVwb3NpdF9yZWZlcmVuY2UYAi'
    'ABKAlSEGRlcG9zaXRSZWZlcmVuY2USFgoGc3RhdHVzGAMgASgJUgZzdGF0dXMSGgoIY3VycmVu'
    'Y3kYBCABKAlSCGN1cnJlbmN5EiUKDmRlcG9zaXRfYW1vdW50GAUgASgJUg1kZXBvc2l0QW1vdW'
    '50EiMKDWZpYXRfY3VycmVuY3kYBiABKAlSDGZpYXRDdXJyZW5jeRIlCg5wcm9jZWVkc19taW5v'
    'chgHIAEoA1INcHJvY2VlZHNNaW5vchIbCglmZWVfbWlub3IYCCABKANSCGZlZU1pbm9yEiEKDH'
    'BheW91dF9taW5vchgJIAEoA1ILcGF5b3V0TWlub3ISKQoQZGVzdGluYXRpb25fa2luZBgKIAEo'
    'CVIPZGVzdGluYXRpb25LaW5kEhsKCWJhbmtfY29kZRgLIAEoCVIIYmFua0NvZGUSJQoOYWNjb3'
    'VudF9udW1iZXIYDCABKAlSDWFjY291bnROdW1iZXISIQoMYWNjb3VudF9uYW1lGA0gASgJUgth'
    'Y2NvdW50TmFtZRIxChR3aXRoZHJhd2FsX3JlZmVyZW5jZRgOIAEoCVITd2l0aGRyYXdhbFJlZm'
    'VyZW5jZRIWCgZyZWFzb24YDyABKAlSBnJlYXNvbhI5CgpjcmVhdGVkX2F0GBAgASgLMhouZ29v'
    'Z2xlLnByb3RvYnVmLlRpbWVzdGFtcFIJY3JlYXRlZEF0EjMKB3NvbGRfYXQYESABKAsyGi5nb2'
    '9nbGUucHJvdG9idWYuVGltZXN0YW1wUgZzb2xkQXQSPQoMY29tcGxldGVkX2F0GBIgASgLMhou'
    'Z29vZ2xlLnByb3RvYnVmLlRpbWVzdGFtcFILY29tcGxldGVkQXQSGgoIdGVybWluYWwYEyABKA'
    'hSCHRlcm1pbmFsEhIKBG1vZGUYFCABKAlSBG1vZGU=');

@$core.Deprecated('Use listDepositRoutingsRequestDescriptor instead')
const ListDepositRoutingsRequest$json = {
  '1': 'ListDepositRoutingsRequest',
  '2': [
    {'1': 'user_id', '3': 1, '4': 1, '5': 9, '10': 'userId'},
    {'1': 'limit', '3': 2, '4': 1, '5': 5, '10': 'limit'},
    {'1': 'status', '3': 3, '4': 1, '5': 9, '10': 'status'},
  ],
};

/// Descriptor for `ListDepositRoutingsRequest`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDepositRoutingsRequestDescriptor =
    $convert.base64Decode(
        'ChpMaXN0RGVwb3NpdFJvdXRpbmdzUmVxdWVzdBIXCgd1c2VyX2lkGAEgASgJUgZ1c2VySWQSFA'
        'oFbGltaXQYAiABKAVSBWxpbWl0EhYKBnN0YXR1cxgDIAEoCVIGc3RhdHVz');

@$core.Deprecated('Use listDepositRoutingsResponseDescriptor instead')
const ListDepositRoutingsResponse$json = {
  '1': 'ListDepositRoutingsResponse',
  '2': [
    {
      '1': 'routings',
      '3': 1,
      '4': 3,
      '5': 11,
      '6': '.pb.DepositRouting',
      '10': 'routings'
    },
  ],
};

/// Descriptor for `ListDepositRoutingsResponse`. Decode as a `google.protobuf.DescriptorProto`.
final $typed_data.Uint8List listDepositRoutingsResponseDescriptor =
    $convert.base64Decode(
        'ChtMaXN0RGVwb3NpdFJvdXRpbmdzUmVzcG9uc2USLgoIcm91dGluZ3MYASADKAsyEi5wYi5EZX'
        'Bvc2l0Um91dGluZ1IIcm91dGluZ3M=');
