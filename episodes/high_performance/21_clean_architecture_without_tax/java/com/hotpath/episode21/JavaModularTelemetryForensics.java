// Copyright 2026 Hot Path C++ Authors
//
// Licensed under the Apache License, Version 2.0 (the "License");
// you may not use this file except in compliance with the License.
// You may obtain a copy of the License at
//
//     http://www.apache.org/licenses/LICENSE-2.0
//
// Unless required by applicable law or agreed to in writing, software
// distributed under the License is distributed on an "AS IS" BASIS,
// WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
// See the License for the specific language governing permissions and
// limitations under the License.

package com.hotpath.episode21;

import com.sun.management.ThreadMXBean;
import java.lang.management.GarbageCollectorMXBean;
import java.lang.management.ManagementFactory;
import java.nio.charset.StandardCharsets;
import java.util.Arrays;
import java.util.HashMap;
import java.util.List;
import java.util.Map;
import java.util.concurrent.CountDownLatch;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.atomic.AtomicInteger;

/**
 * Production-scale Java 25 LTS telemetry pipeline (`8,388,608` spans, multi-GB live & requested
 * heap RAM, 16-core throughput & {@code p99} latency) and 3-layer Clean Architecture W3C {@code
 * traceparent} wire ingestion (`4,194,304` wire frames) for Episode 21.
 */
public final class JavaModularTelemetryForensics {

  // ===========================================================================
  // Named Domain, Protocol & Execution Constants (Zero Magic Numbers)
  // ===========================================================================

  public static final int SPAN_BATCH_SIZE = 1024;
  public static final int PARALLEL_TASK_SPAN_SLICE = 16384;
  public static final int PARALLEL_WIRE_TASK_SLICE = 4096;
  public static final int HISTOGRAM_BUCKETS = 8;
  public static final int HISTOGRAM_BUCKET_MASK = HISTOGRAM_BUCKETS - 1;
  public static final int REGION_COUNT = 4;
  public static final int REGION_INDEX_MASK = REGION_COUNT - 1;
  public static final int SERVICE_DICTIONARY_SIZE = 4;
  public static final int SERVICE_DICTIONARY_MASK = SERVICE_DICTIONARY_SIZE - 1;

  public static final int BASIS_POINTS_SCALE = 10_000;
  public static final int DEFAULT_ENTERPRISE_RATE_BPS = 15_000;
  public static final int DEFAULT_STANDARD_SAMPLE_MODULUS = 2;
  public static final int DEFAULT_ENTERPRISE_SAMPLE_MODULUS = 1;
  public static final int DEFAULT_FALLBACK_SLO_US = 15_000;
  public static final int DEFAULT_FALLBACK_ROUTE_WEIGHT = 10;
  public static final int MAX_CLAMP_REQUEST_BYTES = 16 * 1024 * 1024;
  public static final int MAX_WIRE_FRAME_BYTES = 4096;
  public static final long MAX_VALID_SPAN_DURATION_US = 60_000_000L;

  public static final String PUBLIC_API_ROUTE_PREFIX = "/api/v2/";
  public static final int HTTP_STATUS_OK = 200;
  public static final long HTTP_MIN_VALID_STATUS = 100L;
  public static final int HTTP_ERROR_SAMPLE_BYPASS_STATUS = 400;
  public static final int HTTP_SERVER_ERROR_STATUS = 500;
  public static final long HTTP_MAX_VALID_STATUS = 599L;

  public static final int MICROSECONDS_PER_MILLISECOND = 1_000;
  public static final int MICROSECONDS_PER_BILLING_TICK = 250;
  public static final int REQUEST_BYTES_PER_KIB_SHIFT = 10;
  public static final int INT32_MSB_INDEX = Integer.SIZE - 1;

  public static final int SCALE_SPAN_COUNT = 8_388_608;
  public static final int SCALE_WIRE_COUNT = 4_194_304;
  public static final int NODE_WORKER_THREADS = 16;
  public static final long DEFAULT_SPAN_DATASET_SEED = 0xE21C0FFEEL;
  public static final long DEFAULT_WIRE_DATASET_SEED = 0xBADC0DE21L;

  public static final int FLAG_ENTERPRISE = 1;
  public static final int FLAG_SLO_BREACH = 1 << 1;
  public static final int FLAG_CRITICAL_ROUTE = 1 << 2;
  public static final int FLAG_QUERY_REDACTED = 1 << 3;

  // Structured WireParseError codes matching C++ WireParseError enum.
  public static final int ERR_OK = 0;
  public static final int ERR_EMPTY_OR_OVERSIZED_FRAME = 1;
  public static final int ERR_MALFORMED_TRACEPARENT = 2;
  public static final int ERR_INVALID_TENANT_FIELD = 3;
  public static final int ERR_INVALID_STATUS_FIELD = 4;
  public static final int ERR_INVALID_DURATION_FIELD = 5;
  public static final int ERR_INVALID_BYTES_OR_TARGET = 6;
  public static final int ERR_SUSPENDED_TENANT = 7;
  public static final int WIRE_ERROR_CODE_COUNT = 8;

  // W3C `traceparent` (`00-<32-hex-trace-id>-<16-hex-span-id>-<2-hex-flags>|...`) layout offsets.
  private static final String W3C_VERSION_PREFIX = "00-";
  private static final int W3C_HEX64_CHARS = 16;
  private static final int W3C_TRACE_ID_HI_OFFSET = 3;
  private static final int W3C_TRACE_ID_LO_OFFSET = 19;
  private static final int W3C_TRACE_SPAN_DASH_OFFSET = 35;
  private static final int W3C_SPAN_ID_OFFSET = 36;
  private static final int W3C_SPAN_FLAGS_DASH_OFFSET = 52;
  private static final int W3C_FLAGS_HI_OFFSET = 53;
  private static final int W3C_FLAGS_LO_OFFSET = 54;
  private static final int W3C_HEADER_DELIMITER_OFFSET = 55;
  private static final int W3C_FIELDS_START_OFFSET = 56;
  private static final int MIN_WIRE_FRAME_CHARS = 64;
  private static final int WIRE_KV_PREFIX_CHARS = 2;
  private static final int WIRE_SVC_PREFIX_CHARS = 4;

  private static final int HEX_ALPHA_VALUE_BASE = 10;
  private static final int BITS_PER_HEX_NIBBLE = 4;
  private static final long DECIMAL_RADIX = 10L;
  private static final int STRING_HASH_MULTIPLIER = 31;
  private static final int UNSIGNED_BYTE_MASK = 0xFF;
  private static final long HEX_NIBBLE_MASK = 0xFL;

  // Zipfian tenant and skewed HTTP target synthesis constants matching C++ bit-for-bit.
  private static final long CATALOG_TENANT_COUNT = 512L;
  private static final long SUSPENDED_TENANT_MODULUS = 17L;
  private static final long ENTERPRISE_TENANT_MODULUS = 5L;
  private static final long FALLBACK_ACTIVE_TENANT_ID = 1L;
  private static final long ZIPF_PERCENT_SCALE = 100L;
  private static final long ZIPF_HOT_CUTOFF_PCT = 60L;
  private static final long ZIPF_WARM_CUTOFF_PCT = 85L;
  private static final int ZIPF_SUB_BUCKET_SHIFT = 8;
  private static final long ZIPF_HOT_TENANT_START = 1L;
  private static final long ZIPF_HOT_TENANT_MASK = 15L;
  private static final long ZIPF_WARM_TENANT_START = 17L;
  private static final long ZIPF_WARM_TENANT_MASK = 63L;
  private static final long ZIPF_COLD_TENANT_START = 81L;
  private static final long ZIPF_COLD_TENANT_COUNT = 432L;

  private static final long SPLITMIX_GAMMA = 0x9E3779B97F4A7C15L;
  private static final long SPLITMIX_MUL_1 = 0xBF58476D1CE4E5B9L;
  private static final long SPLITMIX_MUL_2 = 0x94D049BB133111EBL;
  private static final int SPLITMIX_SHIFT_1 = 30;
  private static final int SPLITMIX_SHIFT_2 = 27;
  private static final int SPLITMIX_SHIFT_3 = 31;

  private static final int SPAN_HEAP_AGING_RING_SIZE = 256;
  private static final int SPAN_HEAP_AGING_STRIDE = 7;
  private static final int SPAN_HEAP_AGING_MIN_BYTES = 36;
  private static final long SPAN_HEAP_AGING_EXTRA_MASK = 63L;
  private static final int SCRATCH_ARENA_BYTES_PER_ROW = 64;

  private static final long BASE_EPOCH_TIMESTAMP_NS = 1_700_000_000_000_000_000L;
  private static final long INTER_SPAN_TIMESTAMP_STEP_NS = 25_000L;
  private static final long NON_ZERO_TRACE_HIGH_BIT = 0x8000000000000000L;
  private static final int MIN_SPAN_DURATION_US = 150;
  private static final long SPAN_DURATION_RANGE_US = 28_000L;
  private static final int MIN_SPAN_REQUEST_BYTES = 256;
  private static final long SPAN_REQUEST_BYTES_RANGE = 32_768L;
  private static final int REQUEST_BYTES_PRNG_SHIFT = 16;
  private static final int STATUS_PRNG_SHIFT = 20;
  private static final int REGION_PRNG_SHIFT = 40;
  private static final int SERVICE_PRNG_SHIFT = 8;

  private static final int WIRE_HEAP_AGING_RING_SIZE = 128;
  private static final int WIRE_HEAP_AGING_STRIDE = 5;
  private static final int WIRE_HEAP_AGING_MIN_BYTES = 48;
  private static final long WIRE_HEAP_AGING_EXTRA_MASK = 31L;
  private static final long NON_ZERO_TRACE_HI_TAG = 0x1000L;
  private static final long NON_ZERO_TRACE_LO_TAG = 0x2000L;
  private static final long NON_ZERO_SPAN_ID_TAG = 0x1L;
  private static final int MIN_WIRE_DURATION_US = 120;
  private static final long WIRE_DURATION_RANGE_US = 18_000L;
  private static final int WIRE_BYTES_PRNG_SHIFT = 12;
  private static final long WIRE_REQUEST_BYTES_RANGE = 8_192L;
  private static final long ERROR_SCHEDULE_PRIME_MUL = 7_919L;
  private static final long ERROR_SCHEDULE_PRIME_ADD = 104_729L;
  private static final int WIRE_FAULT_KIND_MASK = 3;
  private static final int CORRUPT_HEX_CHAR_INDEX = 7;

  private static final int GC_SETTLE_PASSES = 3;
  private static final long GC_SETTLE_SLEEP_MS = 25L;
  private static final int P99_PERCENTILE_NUMERATOR = 99;
  private static final int PERCENTILE_DENOMINATOR = 100;
  private static final double NANOS_PER_MILLISECOND = 1_000_000.0;
  private static final double NANOS_PER_SECOND = 1_000_000_000.0;
  private static final double ITEMS_PER_MILLION = 1_000_000.0;
  private static final double BYTES_PER_MIB = 1024.0 * 1024.0;
  private static final double BPS_TO_PERCENT_DIVISOR = 100.0;

  private static final String[] HTTP_TARGETS = {
    "/api/v2/checkout/authorize?client=ios&token=9f81c2e4a7b3",
    "/api/v2/checkout/confirm?order_ref=88219&session=ab41f90c",
    "/api/v2/payments/settle",
    "/api/v2/catalog/reserve?sku=SKU-99214&warehouse=eu-west-1",
    "/api/v2/search/query?q=mechanical+keyboard&page=1",
    "/api/v2/accounts/refresh?device_id=441092a",
    "/api/v2/billing/rollup",
    "/internal/healthz/readiness?probe=kubelet"
  };

  private static final byte[][] HTTP_TARGET_UTF8 = {
    HTTP_TARGETS[0].getBytes(StandardCharsets.US_ASCII),
    HTTP_TARGETS[1].getBytes(StandardCharsets.US_ASCII),
    HTTP_TARGETS[2].getBytes(StandardCharsets.US_ASCII),
    HTTP_TARGETS[3].getBytes(StandardCharsets.US_ASCII),
    HTTP_TARGETS[4].getBytes(StandardCharsets.US_ASCII),
    HTTP_TARGETS[5].getBytes(StandardCharsets.US_ASCII),
    HTTP_TARGETS[6].getBytes(StandardCharsets.US_ASCII),
    HTTP_TARGETS[7].getBytes(StandardCharsets.US_ASCII)
  };

  private static final String[] SERVICE_NAMES = {
    "checkout-edge-gateway-prod",
    "payments-settlement-engine",
    "catalog-inventory-service",
    "search-discovery-backend"
  };

  private static final int[] STATUSES = {200, 200, 200, 201, 200, 404, 500, 503};
  private static final long STATUSES_INDEX_MASK = STATUSES.length - 1L;
  private static final int[] SKEWED_TARGET_SLOTS = {0, 0, 0, 1, 1, 2, 3, 3, 3, 4, 4, 4, 4, 5, 6, 7};
  private static final long SKEWED_TARGET_SLOT_MASK = SKEWED_TARGET_SLOTS.length - 1L;
  private static final char[] HEX_CHARS = "0123456789abcdef".toCharArray();

  private static long selectZipfianTenant(long r) {
    long bucket = Long.remainderUnsigned(r, ZIPF_PERCENT_SCALE);
    long sub = r >>> ZIPF_SUB_BUCKET_SHIFT;
    if (bucket < ZIPF_HOT_CUTOFF_PCT) {
      return ZIPF_HOT_TENANT_START + (sub & ZIPF_HOT_TENANT_MASK);
    }
    if (bucket < ZIPF_WARM_CUTOFF_PCT) {
      return ZIPF_WARM_TENANT_START + (sub & ZIPF_WARM_TENANT_MASK);
    }
    return ZIPF_COLD_TENANT_START + Long.remainderUnsigned(sub, ZIPF_COLD_TENANT_COUNT);
  }

  private static int selectSkewedTargetIndex(long r) {
    return SKEWED_TARGET_SLOTS[(int) (r & SKEWED_TARGET_SLOT_MASK)];
  }

  private JavaModularTelemetryForensics() {}

  /** Zero-copy ASCII/String slice supporting {@link HashMap} lookup without allocations. */
  public static final class RouteSlice implements CharSequence {
    private String stringBacking;
    private byte[] asciiBacking;
    private int start;
    private int len;
    private int cachedHash;

    public RouteSlice() {}

    public RouteSlice(String exact) {
      resetString(exact, 0, exact.length());
    }

    public void resetString(String source, int startIdx, int endIdx) {
      this.stringBacking = source;
      this.asciiBacking = null;
      this.start = startIdx;
      this.len = endIdx - startIdx;
      int h = 0;
      for (int i = startIdx; i < endIdx; i++) {
        h = STRING_HASH_MULTIPLIER * h + source.charAt(i);
      }
      this.cachedHash = h;
    }

    public void resetAscii(byte[] source, int startIdx, int endIdx) {
      this.stringBacking = null;
      this.asciiBacking = source;
      this.start = startIdx;
      this.len = endIdx - startIdx;
      int h = 0;
      for (int i = startIdx; i < endIdx; i++) {
        h = STRING_HASH_MULTIPLIER * h + (source[i] & UNSIGNED_BYTE_MASK);
      }
      this.cachedHash = h;
    }

    @Override
    public int length() {
      return len;
    }

    @Override
    public char charAt(int index) {
      if (stringBacking != null) {
        return stringBacking.charAt(start + index);
      }
      return (char) (asciiBacking[start + index] & UNSIGNED_BYTE_MASK);
    }

    @Override
    public CharSequence subSequence(int s, int e) {
      throw new UnsupportedOperationException();
    }

    @Override
    public int hashCode() {
      return cachedHash;
    }

    @Override
    public boolean equals(Object obj) {
      if (this == obj) {
        return true;
      }
      if (!(obj instanceof RouteSlice other) || this.len != other.len) {
        return false;
      }
      for (int i = 0; i < this.len; i++) {
        if (this.charAt(i) != other.charAt(i)) {
          return false;
        }
      }
      return true;
    }
  }

  // ===========================================================================
  // Policy Configuration & Semantic Domain Records
  // ===========================================================================

  /** Subscription tier in {@link TenantPolicy}. */
  public enum TenantTier {
    STANDARD,
    ENTERPRISE
  }

  /** Per-tenant ingestion, tail-sampling, and rate multiplier policy. */
  public record TenantPolicy(
      boolean active, TenantTier tier, int sampleModulus, int rateMultiplierBps) {}

  /** Per-route SLO threshold and base billing weight. */
  public record RouteSloPolicy(int sloThresholdUs, int baseWeight, boolean criticalRoute) {}

  /**
   * Configurable fallback thresholds and frame safety bounds owned by {@link
   * TelemetryPolicyCatalog}, eliminating hardcoded magic numbers inside stage evaluators and
   * enabling unit tests with custom policy thresholds.
   */
  public record TelemetryPolicyDefaults(
      int fallbackSloThresholdUs,
      int fallbackRouteWeight,
      int defaultRateBps,
      int maxClampRequestBytes,
      int maxWireFrameBytes,
      long maxWireDurationUs) {
    public static TelemetryPolicyDefaults standard() {
      return new TelemetryPolicyDefaults(
          DEFAULT_FALLBACK_SLO_US,
          DEFAULT_FALLBACK_ROUTE_WEIGHT,
          BASIS_POINTS_SCALE,
          MAX_CLAMP_REQUEST_BYTES,
          MAX_WIRE_FRAME_BYTES,
          MAX_VALID_SPAN_DURATION_US);
    }
  }

  /** Shared immutable control-plane policy catalog. */
  public static final class TelemetryPolicyCatalog {
    public final TelemetryPolicyDefaults defaults;
    public final Map<Long, TenantPolicy> tenants = new HashMap<>(1024);
    public final Map<String, RouteSloPolicy> routeSlosByString = new HashMap<>(16);
    public final Map<RouteSlice, RouteSloPolicy> routeSlosBySlice = new HashMap<>(16);
    public final Map<String, Integer> serviceWeights = new HashMap<>(8);
    public final Map<RouteSlice, Integer> serviceWeightsBySlice = new HashMap<>(8);
    public final int[] regionRateBps = {10_000, 11_500, 12_500, 10_500};

    public TelemetryPolicyCatalog() {
      this(TelemetryPolicyDefaults.standard());
    }

    public TelemetryPolicyCatalog(TelemetryPolicyDefaults defaults) {
      this.defaults = defaults;
    }

    public void addRoute(String route, RouteSloPolicy policy) {
      routeSlosByString.put(route, policy);
      routeSlosBySlice.put(new RouteSlice(route), policy);
    }

    public void addServiceWeight(String serviceName, int weight) {
      serviceWeights.put(serviceName, weight);
      serviceWeightsBySlice.put(new RouteSlice(serviceName), weight);
    }
  }

  /** Semantic input query for Stage 2 tenant authorization and sampling. */
  public record TenantPolicyQuery(long tenantId, long traceIdLo, int httpStatus) {}

  /** Stage 2 evaluation output returned when a span is retained. */
  public record TenantPolicyDecision(int rateMultiplierBps, int addedFlags) {}

  /** Semantic input query for Stage 3 route SLO evaluation with pre-resolved service weight. */
  public record ResolvedRouteSloQuery(
      CharSequence sanitizedRoute, int serviceWeight, int durationUs, int httpStatus) {}

  /** Semantic input query for Stage 3 route SLO evaluation resolving {@code serviceName}. */
  public record ServiceRouteSloQuery(
      CharSequence sanitizedRoute, String serviceName, int durationUs, int httpStatus) {}

  /** Stage 3 route SLO evaluation output returned by value. */
  public record RouteSloEvaluation(int effectiveWeight, int latencyBucket, int addedFlags) {}

  /** Semantic input work and rate multipliers for Stage 4 regional billing. */
  public record BillingWorkInput(
      int durationUs, int requestBytes, int baseWeight, int tenantRateBps, int regionRateBps) {}

  /** Builds the deterministic 512-tenant, 7-route & 4-service production catalog matching C++. */
  public static TelemetryPolicyCatalog buildProductionPolicyCatalog() {
    TelemetryPolicyCatalog catalog = new TelemetryPolicyCatalog();
    for (long tid = 1; tid <= CATALOG_TENANT_COUNT; tid++) {
      boolean active = (tid % SUSPENDED_TENANT_MODULUS) != 0L;
      boolean enterprise = (tid % ENTERPRISE_TENANT_MODULUS) == 0L;
      catalog.tenants.put(
          tid,
          new TenantPolicy(
              active,
              enterprise ? TenantTier.ENTERPRISE : TenantTier.STANDARD,
              enterprise ? DEFAULT_ENTERPRISE_SAMPLE_MODULUS : DEFAULT_STANDARD_SAMPLE_MODULUS,
              enterprise ? DEFAULT_ENTERPRISE_RATE_BPS : BASIS_POINTS_SCALE));
    }
    catalog.addRoute("/api/v2/checkout/authorize", new RouteSloPolicy(5_000, 25, true));
    catalog.addRoute("/api/v2/checkout/confirm", new RouteSloPolicy(6_000, 30, true));
    catalog.addRoute("/api/v2/payments/settle", new RouteSloPolicy(8_000, 35, true));
    catalog.addRoute("/api/v2/catalog/reserve", new RouteSloPolicy(12_000, 15, false));
    catalog.addRoute("/api/v2/search/query", new RouteSloPolicy(20_000, 12, false));
    catalog.addRoute("/api/v2/accounts/refresh", new RouteSloPolicy(10_000, 10, false));
    catalog.addRoute("/api/v2/billing/rollup", new RouteSloPolicy(40_000, 20, false));

    catalog.addServiceWeight("checkout-edge-gateway-prod", 6);
    catalog.addServiceWeight("payments-settlement-engine", 8);
    catalog.addServiceWeight("catalog-inventory-service", 4);
    catalog.addServiceWeight("search-discovery-backend", 3);
    return catalog;
  }

  /** Row-oriented incoming RPC telemetry span (`5` live Java heap objects per span). */
  public record RawTelemetrySpan(
      long timestampNs,
      long tenantId,
      long traceIdLo,
      int durationUs,
      int requestBytes,
      int httpStatus,
      int regionId,
      String httpTarget,
      String serviceName) {}

  /** Slice descriptor over a {@link RawTelemetrySpan} array (analogous to {@code std::span}). */
  public record SpanSlice(RawTelemetrySpan[] items, int offset, int length) {
    public static SpanSlice ofAll(RawTelemetrySpan[] items) {
      return new SpanSlice(items, 0, items.length);
    }
  }

  /**
   * Columnar 1,024-span ingestion chunk modeled on CNCF OpenTelemetry {@code OTel-Arrow} and DuckDB
   * {@code DataChunk} (stores exact unredacted UTF-8 HTTP target bytes in {@code httpTargetArena}).
   */
  public static final class ColumnarSpanChunk {
    public final long[] timestampNs = new long[SPAN_BATCH_SIZE];
    public final long[] tenantId = new long[SPAN_BATCH_SIZE];
    public final long[] traceIdLo = new long[SPAN_BATCH_SIZE];
    public final int[] durationUs = new int[SPAN_BATCH_SIZE];
    public final int[] requestBytes = new int[SPAN_BATCH_SIZE];
    public final short[] httpStatus = new short[SPAN_BATCH_SIZE];
    public final short[] regionId = new short[SPAN_BATCH_SIZE];
    public final int[] httpTargetOffsets = new int[SPAN_BATCH_SIZE + 1];
    public byte[] httpTargetArena;
    public final String[] serviceDictionary = new String[SERVICE_DICTIONARY_SIZE];
    public final byte[] serviceDictId = new byte[SPAN_BATCH_SIZE];
    public int count;
  }

  /** Slice descriptor over a {@link ColumnarSpanChunk} array. */
  public record ChunkSlice(ColumnarSpanChunk[] chunks, int offset, int length) {
    public static ChunkSlice ofAll(ColumnarSpanChunk[] chunks) {
      return new ChunkSlice(chunks, 0, chunks.length);
    }
  }

  /** Idiomatic immutable domain DTO passed across {@link ValueSpanStage} boundaries. */
  public record OwnedSpanDto(
      long timestampNs,
      long tenantId,
      long traceIdLo,
      int durationUs,
      int requestBytes,
      int tenantRateBps,
      int baseWeight,
      int flags,
      long billableUnits,
      int httpStatus,
      int regionId,
      int latencyBucket,
      String sanitizedRoute,
      String serviceName) {

    /** Creates an initial DTO from a {@link RawTelemetrySpan} and policy defaults. */
    public static OwnedSpanDto fromRaw(RawTelemetrySpan raw, TelemetryPolicyDefaults defaults) {
      return new OwnedSpanDto(
          raw.timestampNs(),
          raw.tenantId(),
          raw.traceIdLo(),
          raw.durationUs(),
          raw.requestBytes(),
          defaults.defaultRateBps(),
          defaults.fallbackRouteWeight(),
          0,
          0L,
          raw.httpStatus(),
          raw.regionId(),
          0,
          raw.httpTarget(),
          raw.serviceName());
    }

    /** Returns an updated DTO after Stage 1 HTTP target PII redaction and byte clamping. */
    public OwnedSpanDto afterSanitize(String cleanRoute, int clampedBytes, int addedFlags) {
      return new OwnedSpanDto(
          timestampNs,
          tenantId,
          traceIdLo,
          durationUs,
          clampedBytes,
          tenantRateBps,
          baseWeight,
          flags | addedFlags,
          billableUnits,
          httpStatus,
          regionId,
          latencyBucket,
          cleanRoute,
          serviceName);
    }

    /** Returns an updated DTO after Stage 2 tenant authorization and tier rate resolution. */
    public OwnedSpanDto afterTenantPolicy(TenantPolicyDecision decision) {
      return new OwnedSpanDto(
          timestampNs,
          tenantId,
          traceIdLo,
          durationUs,
          requestBytes,
          decision.rateMultiplierBps(),
          baseWeight,
          flags | decision.addedFlags(),
          billableUnits,
          httpStatus,
          regionId,
          latencyBucket,
          sanitizedRoute,
          serviceName);
    }

    /** Returns an updated DTO after Stage 3 route SLO and latency bucket classification. */
    public OwnedSpanDto afterRouteSlo(RouteSloEvaluation slo) {
      return new OwnedSpanDto(
          timestampNs,
          tenantId,
          traceIdLo,
          durationUs,
          requestBytes,
          tenantRateBps,
          slo.effectiveWeight(),
          flags | slo.addedFlags(),
          billableUnits,
          httpStatus,
          regionId,
          slo.latencyBucket(),
          sanitizedRoute,
          serviceName);
    }

    /** Returns an updated DTO carrying Stage 4 computed regional billable units. */
    public OwnedSpanDto withBillableUnits(long computedUnits) {
      return new OwnedSpanDto(
          timestampNs,
          tenantId,
          traceIdLo,
          durationUs,
          requestBytes,
          tenantRateBps,
          baseWeight,
          flags,
          computedUnits,
          httpStatus,
          regionId,
          latencyBucket,
          sanitizedRoute,
          serviceName);
    }
  }

  /** Reusable zero-allocation flyweight cursor for Stage 2 tenant evaluation. */
  public static final class TenantEvalCursor {
    public long tenantId;
    public long traceIdLo;
    public int httpStatus;
    public int outRateMultiplierBps;
    public int outAddedFlags;

    public void setQuery(long tenantId, long traceIdLo, int httpStatus) {
      this.tenantId = tenantId;
      this.traceIdLo = traceIdLo;
      this.httpStatus = httpStatus;
    }
  }

  /** Reusable zero-allocation flyweight cursor for Stage 3 route SLO evaluation. */
  public static final class RouteSloEvalCursor {
    public String routeString;
    public RouteSlice routeSlice;
    public String serviceName;
    public int preResolvedServiceWeight;
    public int durationUs;
    public int httpStatus;
    public int outEffectiveWeight;
    public int outLatencyBucket;
    public int outAddedFlags;

    public void setServiceQuery(
        String routeString, RouteSlice routeSlice, String serviceName, int durationUs, int status) {
      this.routeString = routeString;
      this.routeSlice = routeSlice;
      this.serviceName = serviceName;
      this.durationUs = durationUs;
      this.httpStatus = status;
    }

    public void setResolvedSliceQuery(
        RouteSlice routeSlice, int serviceWeight, int durationUs, int status) {
      this.routeString = null;
      this.routeSlice = routeSlice;
      this.preResolvedServiceWeight = serviceWeight;
      this.durationUs = durationUs;
      this.httpStatus = status;
    }
  }

  /** Reusable zero-allocation flyweight cursor for Stage 4 regional billing evaluation. */
  public static final class BillingWorkCursor {
    public int durationUs;
    public int requestBytes;
    public int baseWeight;
    public int tenantRateBps;
    public int regionRateBps;
  }

  /** Reusable borrowed span view cursor avoiding per-stage record and substring allocations. */
  public static final class BorrowedSpanView {
    public long timestampNs;
    public long tenantId;
    public long traceIdLo;
    public int durationUs;
    public int requestBytes;
    public int tenantRateBps;
    public int baseWeight;
    public int flags;
    public long billableUnits;
    public int httpStatus;
    public int regionId;
    public int latencyBucket;
    public String rawTarget;
    public String rawService;
    public int cleanRouteEnd;
    public final RouteSlice lookupSlice = new RouteSlice();
    public final TenantEvalCursor tenantCursor = new TenantEvalCursor();
    public final RouteSloEvalCursor routeSloCursor = new RouteSloEvalCursor();
    public final BillingWorkCursor billingCursor = new BillingWorkCursor();

    public void resetFromRaw(RawTelemetrySpan raw, TelemetryPolicyDefaults defaults) {
      this.timestampNs = raw.timestampNs();
      this.tenantId = raw.tenantId();
      this.traceIdLo = raw.traceIdLo();
      this.durationUs = raw.durationUs();
      this.requestBytes = raw.requestBytes();
      this.tenantRateBps = defaults.defaultRateBps();
      this.baseWeight = defaults.fallbackRouteWeight();
      this.flags = 0;
      this.billableUnits = 0L;
      this.httpStatus = raw.httpStatus();
      this.regionId = raw.regionId();
      this.latencyBucket = 0;
      this.rawTarget = raw.httpTarget();
      this.rawService = raw.serviceName();
      this.cleanRouteEnd = raw.httpTarget().length();
    }
  }

  /**
   * L1/L2-resident 1,024-span workspace operating over either {@link ColumnarSpanChunk} or {@link
   * RawTelemetrySpan} slices via the exact same {@link BatchSpanStage} plugins.
   */
  public static final class SpanBatch {
    public ColumnarSpanChunk columnar;
    public RawTelemetrySpan[] rawBacking;
    public int rawOffset;
    public final short[] sel = new short[SPAN_BATCH_SIZE];
    public final int[] cleanRouteStart = new int[SPAN_BATCH_SIZE];
    public final int[] cleanRouteEnd = new int[SPAN_BATCH_SIZE];
    public final int[] flags = new int[SPAN_BATCH_SIZE];
    public final int[] tenantRateBps = new int[SPAN_BATCH_SIZE];
    public final int[] baseWeight = new int[SPAN_BATCH_SIZE];
    public final int[] durationUs = new int[SPAN_BATCH_SIZE];
    public final int[] requestBytes = new int[SPAN_BATCH_SIZE];
    public final int[] regionRateBps = new int[SPAN_BATCH_SIZE];
    public final long[] billableUnits = new long[SPAN_BATCH_SIZE];
    public final int[] latencyBucket = new int[SPAN_BATCH_SIZE];
    public final RouteSlice lookupSlice = new RouteSlice();
    public final TenantEvalCursor tenantCursor = new TenantEvalCursor();
    public final RouteSloEvalCursor routeSloCursor = new RouteSloEvalCursor();
    public final BillingWorkCursor billingCursor = new BillingWorkCursor();
    public int size;
  }

  /** Completed span fields accumulated into {@link SpanMetricsAccumulator}. */
  public record CompletedSpanMetrics(
      int flags, int requestBytes, long billableUnits, int latencyBucket) {}

  /** Mutable per-slice metrics accumulator eliminating rollup duplication across designs. */
  private static final class SpanMetricsAccumulator {
    long acceptedSpans;
    long redactedRoutes;
    long sloBreaches;
    long criticalRequestBytes;
    long totalBillableUnits;
    final long[] histogram = new long[HISTOGRAM_BUCKETS];

    private void recordFields(int flags, int requestBytes, long billableUnits, int latencyBucket) {
      acceptedSpans++;
      totalBillableUnits += billableUnits;
      histogram[latencyBucket & HISTOGRAM_BUCKET_MASK]++;
      if ((flags & FLAG_QUERY_REDACTED) != 0) {
        redactedRoutes++;
      }
      if ((flags & FLAG_SLO_BREACH) != 0) {
        sloBreaches++;
      }
      if ((flags & FLAG_CRITICAL_ROUTE) != 0) {
        criticalRequestBytes += requestBytes;
      }
    }

    void recordSpan(CompletedSpanMetrics span) {
      recordFields(span.flags(), span.requestBytes(), span.billableUnits(), span.latencyBucket());
    }

    void recordOwnedDto(OwnedSpanDto dto) {
      recordFields(dto.flags(), dto.requestBytes(), dto.billableUnits(), dto.latencyBucket());
    }

    void recordBorrowedView(BorrowedSpanView view) {
      recordFields(view.flags, view.requestBytes, view.billableUnits, view.latencyBucket);
    }

    void recordBatchSlot(SpanBatch batch, int slot) {
      recordFields(
          batch.flags[slot],
          batch.requestBytes[slot],
          batch.billableUnits[slot],
          batch.latencyBucket[slot]);
    }

    PipelineMetricsSnapshot toSnapshot() {
      return new PipelineMetricsSnapshot(
          acceptedSpans,
          redactedRoutes,
          sloBreaches,
          criticalRequestBytes,
          totalBillableUnits,
          histogram);
    }
  }

  /** Deterministic rollup output verified identically across C++ and Java 25. */
  public record PipelineMetricsSnapshot(
      long acceptedSpans,
      long redactedRoutes,
      long sloBreaches,
      long criticalRequestBytes,
      long totalBillableUnits,
      long[] histogram) {
    @Override
    public boolean equals(Object obj) {
      if (!(obj instanceof PipelineMetricsSnapshot other)) {
        return false;
      }
      return acceptedSpans == other.acceptedSpans
          && redactedRoutes == other.redactedRoutes
          && sloBreaches == other.sloBreaches
          && criticalRequestBytes == other.criticalRequestBytes
          && totalBillableUnits == other.totalBillableUnits
          && Arrays.equals(histogram, other.histogram);
    }

    @Override
    public int hashCode() {
      int h =
          Long.hashCode(acceptedSpans) * STRING_HASH_MULTIPLIER + Long.hashCode(totalBillableUnits);
      return h * STRING_HASH_MULTIPLIER + Arrays.hashCode(histogram);
    }
  }

  /** Decoupled per-span immutable DTO plugin interface. */
  public interface ValueSpanStage {
    OwnedSpanDto process(OwnedSpanDto span);
  }

  /** Decoupled per-span borrowed-view plugin interface. */
  public interface ViewSpanStage {
    boolean process(BorrowedSpanView span);
  }

  /** Decoupled 1,024-span vectorized batch plugin interface. */
  public interface BatchSpanStage {
    void processBatch(SpanBatch batch);
  }

  // ===========================================================================
  // Shared Single-Source Domain Rules (Semantic Records, Zero Magic Numbers)
  // ===========================================================================

  /**
   * Finds the clean route end index of an {@code /api/v2/} HTTP target, or {@code -1} if filtered.
   */
  public static int findCleanRouteEnd(String target) {
    if (target.length() < PUBLIC_API_ROUTE_PREFIX.length()
        || !target.startsWith(PUBLIC_API_ROUTE_PREFIX)) {
      return -1;
    }
    int qPos = target.indexOf('?');
    return qPos >= 0 ? qPos : target.length();
  }

  private static int findCleanRouteEndAscii(byte[] arena, int start, int end) {
    int prefixLen = PUBLIC_API_ROUTE_PREFIX.length();
    if (end - start < prefixLen
        || arena[start] != '/'
        || arena[start + 1] != 'a'
        || arena[start + 2] != 'p'
        || arena[start + 3] != 'i'
        || arena[start + 4] != '/'
        || arena[start + 5] != 'v'
        || arena[start + 6] != '2'
        || arena[start + 7] != '/') {
      return -1;
    }
    for (int i = start + prefixLen; i < end; i++) {
      if (arena[i] == '?') {
        return i;
      }
    }
    return end;
  }

  /** Zero-allocation flyweight Stage 2 evaluator populating {@code cursor} in place. */
  public static boolean evaluateTenantCursor(
      TelemetryPolicyCatalog catalog, TenantEvalCursor cursor) {
    TenantPolicy policy = catalog.tenants.get(cursor.tenantId);
    if (policy == null || !policy.active()) {
      return false;
    }
    if (cursor.httpStatus < HTTP_ERROR_SAMPLE_BYPASS_STATUS
        && policy.sampleModulus() > DEFAULT_ENTERPRISE_SAMPLE_MODULUS
        && Long.remainderUnsigned(cursor.traceIdLo, policy.sampleModulus()) != 0L) {
      return false;
    }
    cursor.outRateMultiplierBps = policy.rateMultiplierBps();
    cursor.outAddedFlags = policy.tier() == TenantTier.ENTERPRISE ? FLAG_ENTERPRISE : 0;
    return true;
  }

  /** Evaluates Stage 2 tenant active status, tier flags, and tail-sampling policy. */
  public static TenantPolicyDecision evaluateTenantPolicy(
      TelemetryPolicyCatalog catalog, TenantPolicyQuery query) {
    TenantEvalCursor cursor = new TenantEvalCursor();
    cursor.setQuery(query.tenantId(), query.traceIdLo(), query.httpStatus());
    if (!evaluateTenantCursor(catalog, cursor)) {
      return null;
    }
    return new TenantPolicyDecision(cursor.outRateMultiplierBps, cursor.outAddedFlags);
  }

  /**
   * Maps a span duration in microseconds into logarithmic latency histogram bucket {@code 0..7}.
   */
  public static int classifyLatencyBucket(int durationUs) {
    if (durationUs < MICROSECONDS_PER_MILLISECOND) {
      return 0;
    }
    int ms = durationUs / MICROSECONDS_PER_MILLISECOND;
    int log2Ms = INT32_MSB_INDEX - Integer.numberOfLeadingZeros(ms);
    return Math.min(HISTOGRAM_BUCKET_MASK, 1 + log2Ms);
  }

  private static RouteSloPolicy lookupRoutePolicy(
      TelemetryPolicyCatalog catalog, CharSequence sanitizedRoute) {
    if (sanitizedRoute instanceof RouteSlice slice) {
      return catalog.routeSlosBySlice.get(slice);
    }
    return catalog.routeSlosByString.get(sanitizedRoute.toString());
  }

  /** Zero-allocation flyweight Stage 3 evaluator with pre-resolved service weight. */
  public static void evaluateResolvedRouteSloCursor(
      TelemetryPolicyCatalog catalog, RouteSloEvalCursor cursor) {
    RouteSloPolicy slo =
        cursor.routeString != null
            ? catalog.routeSlosByString.get(cursor.routeString)
            : catalog.routeSlosBySlice.get(cursor.routeSlice);
    int sloUs = slo != null ? slo.sloThresholdUs() : catalog.defaults.fallbackSloThresholdUs();
    cursor.outEffectiveWeight =
        (slo != null ? slo.baseWeight() : catalog.defaults.fallbackRouteWeight())
            + cursor.preResolvedServiceWeight;
    int addedFlags = 0;
    if (slo != null && slo.criticalRoute()) {
      addedFlags |= FLAG_CRITICAL_ROUTE;
    }
    if (cursor.durationUs > sloUs || cursor.httpStatus >= HTTP_SERVER_ERROR_STATUS) {
      addedFlags |= FLAG_SLO_BREACH;
    }
    cursor.outAddedFlags = addedFlags;
    cursor.outLatencyBucket = classifyLatencyBucket(cursor.durationUs);
  }

  /** Zero-allocation flyweight Stage 3 evaluator resolving {@code cursor.serviceName}. */
  public static void evaluateServiceRouteSloCursor(
      TelemetryPolicyCatalog catalog, RouteSloEvalCursor cursor) {
    Integer svcW = catalog.serviceWeights.get(cursor.serviceName);
    cursor.preResolvedServiceWeight = svcW != null ? svcW : 0;
    evaluateResolvedRouteSloCursor(catalog, cursor);
  }

  /** Evaluates Stage 3 route SLO with a pre-resolved service weight. */
  public static RouteSloEvaluation evaluateResolvedRouteSlo(
      TelemetryPolicyCatalog catalog, ResolvedRouteSloQuery query) {
    RouteSloPolicy slo = lookupRoutePolicy(catalog, query.sanitizedRoute());
    int sloUs = slo != null ? slo.sloThresholdUs() : catalog.defaults.fallbackSloThresholdUs();
    int weight =
        (slo != null ? slo.baseWeight() : catalog.defaults.fallbackRouteWeight())
            + query.serviceWeight();
    int addedFlags = 0;
    if (slo != null && slo.criticalRoute()) {
      addedFlags |= FLAG_CRITICAL_ROUTE;
    }
    if (query.durationUs() > sloUs || query.httpStatus() >= HTTP_SERVER_ERROR_STATUS) {
      addedFlags |= FLAG_SLO_BREACH;
    }
    return new RouteSloEvaluation(weight, classifyLatencyBucket(query.durationUs()), addedFlags);
  }

  /** Evaluates Stage 3 route SLO resolving {@code serviceName} against {@code catalog}. */
  public static RouteSloEvaluation evaluateServiceRouteSlo(
      TelemetryPolicyCatalog catalog, ServiceRouteSloQuery query) {
    Integer svcW = catalog.serviceWeights.get(query.serviceName());
    int resolvedWeight = svcW != null ? svcW : 0;
    return evaluateResolvedRouteSlo(
        catalog,
        new ResolvedRouteSloQuery(
            query.sanitizedRoute(), resolvedWeight, query.durationUs(), query.httpStatus()));
  }

  /** Zero-allocation flyweight Stage 4 regional billing calculator. */
  public static long computeBillableUnitsCursor(BillingWorkCursor cursor) {
    long workUnits =
        (long) cursor.baseWeight
            + Integer.toUnsignedLong(cursor.durationUs / MICROSECONDS_PER_BILLING_TICK)
            + Integer.toUnsignedLong(cursor.requestBytes >>> REQUEST_BYTES_PER_KIB_SHIFT);
    long scaled = (workUnits * cursor.tenantRateBps) / BASIS_POINTS_SCALE;
    return (scaled * cursor.regionRateBps) / BASIS_POINTS_SCALE;
  }

  /** Computes Stage 4 integer regional billable work units from {@link BillingWorkInput}. */
  public static long computeBillableUnits(BillingWorkInput input) {
    long workUnits =
        (long) input.baseWeight()
            + Integer.toUnsignedLong(input.durationUs() / MICROSECONDS_PER_BILLING_TICK)
            + Integer.toUnsignedLong(input.requestBytes() >>> REQUEST_BYTES_PER_KIB_SHIFT);
    long scaled = (workUnits * input.tenantRateBps()) / BASIS_POINTS_SCALE;
    return (scaled * input.regionRateBps()) / BASIS_POINTS_SCALE;
  }

  // ---------------------------------------------------------------------------
  // Stage 1: HTTP Target PII Query Redaction & Health Probe Filter
  // ---------------------------------------------------------------------------

  private static final class SanitizeValueStage implements ValueSpanStage {
    private final TelemetryPolicyCatalog catalog;

    SanitizeValueStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public OwnedSpanDto process(OwnedSpanDto s) {
      if (s.durationUs() == 0) {
        return null;
      }
      String target = s.sanitizedRoute();
      int cleanEnd = findCleanRouteEnd(target);
      if (cleanEnd < 0) {
        return null;
      }
      boolean redacted = cleanEnd < target.length();
      String cleanRoute = redacted ? target.substring(0, cleanEnd) : target;
      int addedFlags = redacted ? FLAG_QUERY_REDACTED : 0;
      int clampedBytes = Math.min(s.requestBytes(), catalog.defaults.maxClampRequestBytes());
      return s.afterSanitize(cleanRoute, clampedBytes, addedFlags);
    }
  }

  private static final class SanitizeViewStage implements ViewSpanStage {
    private final TelemetryPolicyCatalog catalog;

    SanitizeViewStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public boolean process(BorrowedSpanView s) {
      if (s.durationUs == 0) {
        return false;
      }
      int cleanEnd = findCleanRouteEnd(s.rawTarget);
      if (cleanEnd < 0) {
        return false;
      }
      if (cleanEnd < s.rawTarget.length()) {
        s.flags |= FLAG_QUERY_REDACTED;
      }
      s.cleanRouteEnd = cleanEnd;
      s.requestBytes = Math.min(s.requestBytes, catalog.defaults.maxClampRequestBytes());
      return true;
    }
  }

  private static final class SanitizeBatchStage implements BatchSpanStage {
    @Override
    public void processBatch(SpanBatch b) {
      int out = 0;
      int n = b.size;
      if (b.columnar != null) {
        ColumnarSpanChunk col = b.columnar;
        byte[] arena = col.httpTargetArena;
        int[] offsets = col.httpTargetOffsets;
        for (int s = 0; s < n; s++) {
          short idx = b.sel[s];
          if (col.durationUs[idx] == 0) {
            continue;
          }
          int start = offsets[idx];
          int end = offsets[idx + 1];
          int cleanEnd = findCleanRouteEndAscii(arena, start, end);
          if (cleanEnd < 0) {
            continue;
          }
          b.sel[out++] = idx;
          b.cleanRouteStart[idx] = start;
          b.cleanRouteEnd[idx] = cleanEnd;
          b.flags[idx] = cleanEnd < end ? FLAG_QUERY_REDACTED : 0;
        }
      } else {
        RawTelemetrySpan[] backing = b.rawBacking;
        int base = b.rawOffset;
        for (int s = 0; s < n; s++) {
          short idx = b.sel[s];
          RawTelemetrySpan raw = backing[base + idx];
          if (raw.durationUs() == 0) {
            continue;
          }
          String target = raw.httpTarget();
          int cleanEnd = findCleanRouteEnd(target);
          if (cleanEnd < 0) {
            continue;
          }
          b.sel[out++] = idx;
          b.cleanRouteEnd[idx] = cleanEnd;
          b.flags[idx] = cleanEnd < target.length() ? FLAG_QUERY_REDACTED : 0;
        }
      }
      b.size = out;
    }
  }

  // ---------------------------------------------------------------------------
  // Stage 2: Tenant Catalog Lookup & Tail-Sampling Policy
  // ---------------------------------------------------------------------------

  private static final class TenantPolicyValueStage implements ValueSpanStage {
    private final TelemetryPolicyCatalog catalog;

    TenantPolicyValueStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public OwnedSpanDto process(OwnedSpanDto s) {
      TenantPolicyDecision decision =
          evaluateTenantPolicy(
              catalog, new TenantPolicyQuery(s.tenantId(), s.traceIdLo(), s.httpStatus()));
      if (decision == null) {
        return null;
      }
      return s.afterTenantPolicy(decision);
    }
  }

  private static final class TenantPolicyViewStage implements ViewSpanStage {
    private final TelemetryPolicyCatalog catalog;

    TenantPolicyViewStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public boolean process(BorrowedSpanView s) {
      TenantEvalCursor tc = s.tenantCursor;
      tc.setQuery(s.tenantId, s.traceIdLo, s.httpStatus);
      if (!evaluateTenantCursor(catalog, tc)) {
        return false;
      }
      s.tenantRateBps = tc.outRateMultiplierBps;
      s.flags |= tc.outAddedFlags;
      return true;
    }
  }

  private static final class TenantPolicyBatchStage implements BatchSpanStage {
    private final TelemetryPolicyCatalog catalog;

    TenantPolicyBatchStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public void processBatch(SpanBatch b) {
      int out = 0;
      int n = b.size;
      TenantEvalCursor tc = b.tenantCursor;
      if (b.columnar != null) {
        ColumnarSpanChunk col = b.columnar;
        for (int s = 0; s < n; s++) {
          short idx = b.sel[s];
          tc.setQuery(col.tenantId[idx], col.traceIdLo[idx], col.httpStatus[idx]);
          if (!evaluateTenantCursor(catalog, tc)) {
            continue;
          }
          b.tenantRateBps[idx] = tc.outRateMultiplierBps;
          b.flags[idx] |= tc.outAddedFlags;
          b.sel[out++] = idx;
        }
      } else {
        RawTelemetrySpan[] backing = b.rawBacking;
        int base = b.rawOffset;
        for (int s = 0; s < n; s++) {
          short idx = b.sel[s];
          RawTelemetrySpan raw = backing[base + idx];
          tc.setQuery(raw.tenantId(), raw.traceIdLo(), raw.httpStatus());
          if (!evaluateTenantCursor(catalog, tc)) {
            continue;
          }
          b.tenantRateBps[idx] = tc.outRateMultiplierBps;
          b.flags[idx] |= tc.outAddedFlags;
          b.sel[out++] = idx;
        }
      }
      b.size = out;
    }
  }

  // ---------------------------------------------------------------------------
  // Stage 3: Service Route SLO Lookup & Lazy Dense Column Projection
  // ---------------------------------------------------------------------------

  private static final class RouteSloValueStage implements ValueSpanStage {
    private final TelemetryPolicyCatalog catalog;

    RouteSloValueStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public OwnedSpanDto process(OwnedSpanDto s) {
      RouteSloEvaluation slo =
          evaluateServiceRouteSlo(
              catalog,
              new ServiceRouteSloQuery(
                  s.sanitizedRoute(), s.serviceName(), s.durationUs(), s.httpStatus()));
      return s.afterRouteSlo(slo);
    }
  }

  private static final class RouteSloViewStage implements ViewSpanStage {
    private final TelemetryPolicyCatalog catalog;

    RouteSloViewStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public boolean process(BorrowedSpanView s) {
      s.lookupSlice.resetString(s.rawTarget, 0, s.cleanRouteEnd);
      RouteSloEvalCursor rc = s.routeSloCursor;
      rc.setServiceQuery(null, s.lookupSlice, s.rawService, s.durationUs, s.httpStatus);
      evaluateServiceRouteSloCursor(catalog, rc);
      s.baseWeight = rc.outEffectiveWeight;
      s.latencyBucket = rc.outLatencyBucket;
      s.flags |= rc.outAddedFlags;
      return true;
    }
  }

  private static final class RouteSloBatchStage implements BatchSpanStage {
    private final TelemetryPolicyCatalog catalog;

    RouteSloBatchStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public void processBatch(SpanBatch b) {
      int n = b.size;
      int maxClampBytes = catalog.defaults.maxClampRequestBytes();
      RouteSlice slice = b.lookupSlice;
      RouteSloEvalCursor rc = b.routeSloCursor;
      if (b.columnar != null) {
        ColumnarSpanChunk col = b.columnar;
        byte[] arena = col.httpTargetArena;
        int[] dictSvcWeights = new int[col.serviceDictionary.length];
        for (int d = 0; d < col.serviceDictionary.length; d++) {
          Integer w = catalog.serviceWeights.get(col.serviceDictionary[d]);
          dictSvcWeights[d] = w != null ? w : 0;
        }
        for (int s = 0; s < n; s++) {
          short idx = b.sel[s];
          slice.resetAscii(arena, b.cleanRouteStart[idx], b.cleanRouteEnd[idx]);
          int svcW = dictSvcWeights[col.serviceDictId[idx] & SERVICE_DICTIONARY_MASK];
          int dur = col.durationUs[idx];
          rc.setResolvedSliceQuery(slice, svcW, dur, col.httpStatus[idx]);
          evaluateResolvedRouteSloCursor(catalog, rc);
          b.durationUs[s] = dur;
          b.requestBytes[s] = Math.min(col.requestBytes[idx], maxClampBytes);
          b.baseWeight[s] = rc.outEffectiveWeight;
          b.tenantRateBps[s] = b.tenantRateBps[idx];
          b.regionRateBps[s] = catalog.regionRateBps[col.regionId[idx] & REGION_INDEX_MASK];
          b.flags[s] = b.flags[idx] | rc.outAddedFlags;
          b.latencyBucket[s] = rc.outLatencyBucket;
        }
      } else {
        RawTelemetrySpan[] backing = b.rawBacking;
        int base = b.rawOffset;
        for (int s = 0; s < n; s++) {
          short idx = b.sel[s];
          RawTelemetrySpan raw = backing[base + idx];
          slice.resetString(raw.httpTarget(), 0, b.cleanRouteEnd[idx]);
          int dur = raw.durationUs();
          rc.setServiceQuery(null, slice, raw.serviceName(), dur, raw.httpStatus());
          evaluateServiceRouteSloCursor(catalog, rc);
          b.durationUs[s] = dur;
          b.requestBytes[s] = Math.min(raw.requestBytes(), maxClampBytes);
          b.baseWeight[s] = rc.outEffectiveWeight;
          b.tenantRateBps[s] = b.tenantRateBps[idx];
          b.regionRateBps[s] = catalog.regionRateBps[raw.regionId() & REGION_INDEX_MASK];
          b.flags[s] = b.flags[idx] | rc.outAddedFlags;
          b.latencyBucket[s] = rc.outLatencyBucket;
        }
      }
    }
  }

  // ---------------------------------------------------------------------------
  // Stage 4: Regional Billing & Cost Unit Enrichment (Dense Loop in Batch)
  // ---------------------------------------------------------------------------

  private static final class RegionalBillingValueStage implements ValueSpanStage {
    private final TelemetryPolicyCatalog catalog;

    RegionalBillingValueStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public OwnedSpanDto process(OwnedSpanDto s) {
      int regBps = catalog.regionRateBps[s.regionId() & REGION_INDEX_MASK];
      long units =
          computeBillableUnits(
              new BillingWorkInput(
                  s.durationUs(), s.requestBytes(), s.baseWeight(), s.tenantRateBps(), regBps));
      return s.withBillableUnits(units);
    }
  }

  private static final class RegionalBillingViewStage implements ViewSpanStage {
    private final TelemetryPolicyCatalog catalog;

    RegionalBillingViewStage(TelemetryPolicyCatalog catalog) {
      this.catalog = catalog;
    }

    @Override
    public boolean process(BorrowedSpanView s) {
      BillingWorkCursor bc = s.billingCursor;
      bc.durationUs = s.durationUs;
      bc.requestBytes = s.requestBytes;
      bc.baseWeight = s.baseWeight;
      bc.tenantRateBps = s.tenantRateBps;
      bc.regionRateBps = catalog.regionRateBps[s.regionId & REGION_INDEX_MASK];
      s.billableUnits = computeBillableUnitsCursor(bc);
      return true;
    }
  }

  private static final class RegionalBillingBatchStage implements BatchSpanStage {
    @Override
    public void processBatch(SpanBatch b) {
      int n = b.size;
      int[] dur = b.durationUs;
      int[] bytes = b.requestBytes;
      int[] weight = b.baseWeight;
      int[] trate = b.tenantRateBps;
      int[] rrate = b.regionRateBps;
      long[] out = b.billableUnits;
      BillingWorkCursor bc = b.billingCursor;
      for (int s = 0; s < n; s++) {
        bc.durationUs = dur[s];
        bc.requestBytes = bytes[s];
        bc.baseWeight = weight[s];
        bc.tenantRateBps = trate[s];
        bc.regionRateBps = rrate[s];
        out[s] = computeBillableUnitsCursor(bc);
      }
    }
  }

  public static List<ValueSpanStage> makeValueSpanPipeline(TelemetryPolicyCatalog catalog) {
    return List.of(
        new SanitizeValueStage(catalog),
        new TenantPolicyValueStage(catalog),
        new RouteSloValueStage(catalog),
        new RegionalBillingValueStage(catalog));
  }

  public static List<ViewSpanStage> makeViewSpanPipeline(TelemetryPolicyCatalog catalog) {
    return List.of(
        new SanitizeViewStage(catalog),
        new TenantPolicyViewStage(catalog),
        new RouteSloViewStage(catalog),
        new RegionalBillingViewStage(catalog));
  }

  public static List<BatchSpanStage> makeBatchSpanPipeline(TelemetryPolicyCatalog catalog) {
    return List.of(
        new SanitizeBatchStage(),
        new TenantPolicyBatchStage(catalog),
        new RouteSloBatchStage(catalog),
        new RegionalBillingBatchStage());
  }

  // ===========================================================================
  // Slice Execution Methods (Shared by Tests & 16-Core Worker Pool)
  // ===========================================================================

  /**
   * Fused monolith (0 interface calls, 0 {@link OwnedSpanDto} wrappers) using direct local
   * variables and {@link String#substring(int, int)} only when redacting query strings.
   */
  public static PipelineMetricsSnapshot executeFusedMonolithSlice(
      SpanSlice slice, TelemetryPolicyCatalog catalog) {
    SpanMetricsAccumulator acc = new SpanMetricsAccumulator();
    TenantEvalCursor tc = new TenantEvalCursor();
    RouteSloEvalCursor rc = new RouteSloEvalCursor();
    BillingWorkCursor bc = new BillingWorkCursor();
    RawTelemetrySpan[] spans = slice.items();
    int end = slice.offset() + slice.length();
    int maxClampBytes = catalog.defaults.maxClampRequestBytes();

    for (int i = slice.offset(); i < end; i++) {
      RawTelemetrySpan raw = spans[i];
      int dur = raw.durationUs();
      if (dur == 0) {
        continue;
      }
      String target = raw.httpTarget();
      int cleanEnd = findCleanRouteEnd(target);
      if (cleanEnd < 0) {
        continue;
      }
      boolean isRed = cleanEnd < target.length();
      String cleanRoute = isRed ? target.substring(0, cleanEnd) : target;
      int flags = isRed ? FLAG_QUERY_REDACTED : 0;
      int clampedBytes = Math.min(raw.requestBytes(), maxClampBytes);

      tc.setQuery(raw.tenantId(), raw.traceIdLo(), raw.httpStatus());
      if (!evaluateTenantCursor(catalog, tc)) {
        continue;
      }
      flags |= tc.outAddedFlags;

      rc.setServiceQuery(cleanRoute, null, raw.serviceName(), dur, raw.httpStatus());
      evaluateServiceRouteSloCursor(catalog, rc);
      flags |= rc.outAddedFlags;

      bc.durationUs = dur;
      bc.requestBytes = clampedBytes;
      bc.baseWeight = rc.outEffectiveWeight;
      bc.tenantRateBps = tc.outRateMultiplierBps;
      bc.regionRateBps = catalog.regionRateBps[raw.regionId() & REGION_INDEX_MASK];
      long units = computeBillableUnitsCursor(bc);

      acc.recordFields(flags, clampedBytes, units, rc.outLatencyBucket);
    }
    return acc.toSnapshot();
  }

  public static PipelineMetricsSnapshot executeValueSpanSlice(
      SpanSlice slice, List<ValueSpanStage> stages) {
    SpanMetricsAccumulator acc = new SpanMetricsAccumulator();
    TelemetryPolicyDefaults defaults = TelemetryPolicyDefaults.standard();
    RawTelemetrySpan[] spans = slice.items();
    int stageCount = stages.size();
    int end = slice.offset() + slice.length();

    for (int i = slice.offset(); i < end; i++) {
      OwnedSpanDto cur = OwnedSpanDto.fromRaw(spans[i], defaults);
      for (int s = 0; s < stageCount; s++) {
        cur = stages.get(s).process(cur);
        if (cur == null) {
          break;
        }
      }
      if (cur != null) {
        acc.recordOwnedDto(cur);
      }
    }
    return acc.toSnapshot();
  }

  public static PipelineMetricsSnapshot executeViewSpanSlice(
      SpanSlice slice, List<ViewSpanStage> stages) {
    SpanMetricsAccumulator acc = new SpanMetricsAccumulator();
    TelemetryPolicyDefaults defaults = TelemetryPolicyDefaults.standard();
    BorrowedSpanView view = new BorrowedSpanView();
    RawTelemetrySpan[] spans = slice.items();
    int stageCount = stages.size();
    int end = slice.offset() + slice.length();

    for (int i = slice.offset(); i < end; i++) {
      view.resetFromRaw(spans[i], defaults);
      boolean keep = true;
      for (int s = 0; s < stageCount; s++) {
        if (!stages.get(s).process(view)) {
          keep = false;
          break;
        }
      }
      if (keep) {
        acc.recordBorrowedView(view);
      }
    }
    return acc.toSnapshot();
  }

  public static PipelineMetricsSnapshot executeRowBatchSlice(
      SpanSlice slice, List<BatchSpanStage> stages) {
    SpanMetricsAccumulator acc = new SpanMetricsAccumulator();
    SpanBatch batch = new SpanBatch();
    batch.columnar = null;
    batch.rawBacking = slice.items();
    int stageCount = stages.size();

    int offset = slice.offset();
    int end = offset + slice.length();
    while (offset < end) {
      int chunk = Math.min(SPAN_BATCH_SIZE, end - offset);
      batch.rawOffset = offset;
      for (int i = 0; i < chunk; i++) {
        batch.sel[i] = (short) i;
      }
      batch.size = chunk;

      for (int s = 0; s < stageCount; s++) {
        stages.get(s).processBatch(batch);
        if (batch.size == 0) {
          break;
        }
      }

      for (int s = 0; s < batch.size; s++) {
        acc.recordBatchSlot(batch, s);
      }
      offset += chunk;
    }
    return acc.toSnapshot();
  }

  public static PipelineMetricsSnapshot executeColumnarBatchSlice(
      ChunkSlice slice, List<BatchSpanStage> stages) {
    SpanMetricsAccumulator acc = new SpanMetricsAccumulator();
    SpanBatch batch = new SpanBatch();
    ColumnarSpanChunk[] chunks = slice.chunks();
    int stageCount = stages.size();
    int endChunk = slice.offset() + slice.length();

    for (int c = slice.offset(); c < endChunk; c++) {
      ColumnarSpanChunk col = chunks[c];
      batch.columnar = col;
      int n = col.count;
      for (int i = 0; i < n; i++) {
        batch.sel[i] = (short) i;
      }
      batch.size = n;

      for (int s = 0; s < stageCount; s++) {
        stages.get(s).processBatch(batch);
        if (batch.size == 0) {
          break;
        }
      }

      for (int s = 0; s < batch.size; s++) {
        acc.recordBatchSlot(batch, s);
      }
    }
    return acc.toSnapshot();
  }

  public static PipelineMetricsSnapshot mergeSnapshots(PipelineMetricsSnapshot[] parts) {
    long accepted = 0;
    long redacted = 0;
    long breaches = 0;
    long critBytes = 0;
    long billable = 0;
    long[] hist = new long[HISTOGRAM_BUCKETS];
    for (PipelineMetricsSnapshot p : parts) {
      if (p == null) {
        continue;
      }
      accepted += p.acceptedSpans();
      redacted += p.redactedRoutes();
      breaches += p.sloBreaches();
      critBytes += p.criticalRequestBytes();
      billable += p.totalBillableUnits();
      for (int b = 0; b < HISTOGRAM_BUCKETS; b++) {
        hist[b] += p.histogram()[b];
      }
    }
    return new PipelineMetricsSnapshot(accepted, redacted, breaches, critBytes, billable, hist);
  }

  private static long splitMix64(long z) {
    z = (z ^ (z >>> SPLITMIX_SHIFT_1)) * SPLITMIX_MUL_1;
    z = (z ^ (z >>> SPLITMIX_SHIFT_2)) * SPLITMIX_MUL_2;
    return z ^ (z >>> SPLITMIX_SHIFT_3);
  }

  /**
   * Builds a multi-million-span Zipfian-skewed row dataset (`5` distinct heap objects per span)
   * interleaved with heap-aging churn allocations to model realistic long-lived server heaps.
   */
  public static RawTelemetrySpan[] buildAgedSpanDataset(int count, long seed) {
    RawTelemetrySpan[] dataset = new RawTelemetrySpan[count];
    String[] heapAgingRing = new String[SPAN_HEAP_AGING_RING_SIZE];
    int agingMask = SPAN_HEAP_AGING_RING_SIZE - 1;
    long state = seed;

    for (int i = 0; i < count; i++) {
      state += SPLITMIX_GAMMA;
      long r1 = splitMix64(state);
      state += SPLITMIX_GAMMA;
      long r2 = splitMix64(state);

      heapAgingRing[(i * SPAN_HEAP_AGING_STRIDE) & agingMask] =
          new String(
              new byte[SPAN_HEAP_AGING_MIN_BYTES + (int) (r1 & SPAN_HEAP_AGING_EXTRA_MASK)],
              StandardCharsets.US_ASCII);

      long ts = BASE_EPOCH_TIMESTAMP_NS + (long) i * INTER_SPAN_TIMESTAMP_STEP_NS;
      long tenant = selectZipfianTenant(r1);
      long traceLo = r2 | NON_ZERO_TRACE_HIGH_BIT;
      int duration =
          MIN_SPAN_DURATION_US + (int) Long.remainderUnsigned(r2, SPAN_DURATION_RANGE_US);
      int reqBytes =
          MIN_SPAN_REQUEST_BYTES
              + (int)
                  Long.remainderUnsigned(r1 >>> REQUEST_BYTES_PRNG_SHIFT, SPAN_REQUEST_BYTES_RANGE);
      int status = STATUSES[(int) ((r2 >>> STATUS_PRNG_SHIFT) & STATUSES_INDEX_MASK)];
      int region = (int) ((r1 >>> REGION_PRNG_SHIFT) & REGION_INDEX_MASK);
      String target = new String(HTTP_TARGETS[selectSkewedTargetIndex(r1)].toCharArray());
      String service =
          new String(
              SERVICE_NAMES[(int) ((r2 >>> SERVICE_PRNG_SHIFT) & SERVICE_DICTIONARY_MASK)]
                  .toCharArray());

      dataset[i] =
          new RawTelemetrySpan(
              ts, tenant, traceLo, duration, reqBytes, status, region, target, service);
    }
    return dataset;
  }

  /** Builds `ColumnarSpanChunk` blocks containing the exact same unredacted spans as C++. */
  public static ColumnarSpanChunk[] buildColumnarSpanDataset(int count, long seed) {
    int numChunks = (count + SPAN_BATCH_SIZE - 1) / SPAN_BATCH_SIZE;
    ColumnarSpanChunk[] chunks = new ColumnarSpanChunk[numChunks];
    byte[] scratchArena = new byte[SPAN_BATCH_SIZE * SCRATCH_ARENA_BYTES_PER_ROW];
    long state = seed;

    for (int c = 0; c < numChunks; c++) {
      ColumnarSpanChunk chunk = new ColumnarSpanChunk();
      int base = c * SPAN_BATCH_SIZE;
      int n = Math.min(SPAN_BATCH_SIZE, count - base);
      chunk.count = n;
      for (int d = 0; d < SERVICE_NAMES.length; d++) {
        chunk.serviceDictionary[d] = new String(SERVICE_NAMES[d].toCharArray());
      }
      int arenaCursor = 0;
      chunk.httpTargetOffsets[0] = 0;

      for (int i = 0; i < n; i++) {
        state += SPLITMIX_GAMMA;
        long r1 = splitMix64(state);
        state += SPLITMIX_GAMMA;
        long r2 = splitMix64(state);
        int globalIdx = base + i;

        chunk.timestampNs[i] =
            BASE_EPOCH_TIMESTAMP_NS + (long) globalIdx * INTER_SPAN_TIMESTAMP_STEP_NS;
        chunk.tenantId[i] = selectZipfianTenant(r1);
        chunk.traceIdLo[i] = r2 | NON_ZERO_TRACE_HIGH_BIT;
        chunk.durationUs[i] =
            MIN_SPAN_DURATION_US + (int) Long.remainderUnsigned(r2, SPAN_DURATION_RANGE_US);
        chunk.requestBytes[i] =
            MIN_SPAN_REQUEST_BYTES
                + (int)
                    Long.remainderUnsigned(
                        r1 >>> REQUEST_BYTES_PRNG_SHIFT, SPAN_REQUEST_BYTES_RANGE);
        chunk.httpStatus[i] =
            (short) STATUSES[(int) ((r2 >>> STATUS_PRNG_SHIFT) & STATUSES_INDEX_MASK)];
        chunk.regionId[i] = (short) ((r1 >>> REGION_PRNG_SHIFT) & REGION_INDEX_MASK);

        byte[] utf8 = HTTP_TARGET_UTF8[selectSkewedTargetIndex(r1)];
        System.arraycopy(utf8, 0, scratchArena, arenaCursor, utf8.length);
        arenaCursor += utf8.length;
        chunk.httpTargetOffsets[i + 1] = arenaCursor;
        chunk.serviceDictId[i] = (byte) ((r2 >>> SERVICE_PRNG_SHIFT) & SERVICE_DICTIONARY_MASK);
      }
      chunk.httpTargetArena = Arrays.copyOf(scratchArena, arenaCursor);
      chunks[c] = chunk;
    }
    return chunks;
  }

  // ===========================================================================
  // Story 3: 3-Layer Clean Architecture W3C `traceparent` Wire Ingestion
  // ===========================================================================

  /** Slice descriptor over serialized W3C {@code traceparent} wire frames. */
  public record WireFrameSlice(String[] lines, int offset, int length) {
    public static WireFrameSlice ofAll(String[] lines) {
      return new WireFrameSlice(lines, 0, lines.length);
    }
  }

  /** Configuration options for W3C wire dataset synthesis. */
  public record WireDatasetOptions(int count, int errorBps, long seed) {}

  /** Standard exception capturing full JVM call stack across Clean Architecture layers. */
  public static final class WireParseException extends Exception {
    private static final long serialVersionUID = 1L;
    private final int errorCode;

    public WireParseException(int errorCode) {
      super("Rejected telemetry wire frame");
      this.errorCode = errorCode;
    }

    public int errorCode() {
      return errorCode;
    }
  }

  /** Stackless exception suppressing {@code fillInStackTrace()}. */
  public static final class StacklessWireParseException extends Exception {
    private static final long serialVersionUID = 1L;
    private final int errorCode;

    public StacklessWireParseException(int errorCode) {
      super("Rejected telemetry wire frame", null, false, false);
      this.errorCode = errorCode;
    }

    public int errorCode() {
      return errorCode;
    }
  }

  /** Layer 1 Java 25 {@code sealed interface} parse outcome. */
  public sealed interface RawParseOutcome permits ParsedWireSpan, WireParseFailure {}

  /** Layer 2/3 Java 25 {@code sealed interface} policy-validated outcome. */
  public sealed interface ValidatedWireOutcome permits ValidatedWireSpan, WireParseFailure {}

  /** Layer 1 parsed W3C wire span holding zero-copy index ranges into {@code backingLine}. */
  public record ParsedWireSpan(
      long traceIdLo,
      long tenantId,
      int durationUs,
      int requestBytes,
      int httpStatus,
      int regionId,
      String backingLine,
      int serviceStart,
      int serviceEnd,
      int rawTargetStart,
      int rawTargetEnd)
      implements RawParseOutcome {}

  /** Layer 2/3 tenant-authenticated ingress span ready for {@link ColumnarSpanChunk} packing. */
  public record ValidatedWireSpan(
      long traceIdLo,
      long tenantId,
      int durationUs,
      int requestBytes,
      int httpStatus,
      int regionId,
      int tenantRateBps,
      int serviceWeight,
      String backingLine,
      int serviceStart,
      int serviceEnd,
      int rawTargetStart,
      int rawTargetEnd)
      implements ValidatedWireOutcome {}

  /** Structured rejection reason shared across parse and policy layers. */
  public record WireParseFailure(int errorCode) implements RawParseOutcome, ValidatedWireOutcome {}

  /** Thread-local mutable accumulator for batch wire ingestion. */
  public static final class WireIngestAccumulator {
    public long acceptedLines;
    public long rejectedLines;
    public long enterpriseLines;
    public long totalDurationUs;
    public long totalRequestBytes;
    public final long[] errorCounts = new long[WIRE_ERROR_CODE_COUNT];
  }

  /** Immutable summary verified across all Java 25 and C++ wire ingestion contracts. */
  public record WireIngestSummary(
      long acceptedLines,
      long rejectedLines,
      long enterpriseLines,
      long totalDurationUs,
      long totalRequestBytes,
      long[] errorCounts) {
    @Override
    public boolean equals(Object obj) {
      if (!(obj instanceof WireIngestSummary other)) {
        return false;
      }
      return acceptedLines == other.acceptedLines
          && rejectedLines == other.rejectedLines
          && enterpriseLines == other.enterpriseLines
          && totalDurationUs == other.totalDurationUs
          && totalRequestBytes == other.totalRequestBytes
          && Arrays.equals(errorCounts, other.errorCounts);
    }

    @Override
    public int hashCode() {
      return Long.hashCode(acceptedLines) * STRING_HASH_MULTIPLIER + Arrays.hashCode(errorCounts);
    }
  }

  /** Combined output of the unified end-to-end API trace collector. */
  public record EndToEndCollectorReport(WireIngestSummary wire, PipelineMetricsSnapshot pipeline) {}

  private static final class MutableParsedSpan {
    long parsedHex;
    long traceIdLo;
    long tenantId;
    int durationUs;
    int requestBytes;
    int httpStatus;
    int regionId;
    String backingLine;
    int serviceStart;
    int serviceEnd;
    int rawTargetStart;
    int rawTargetEnd;
  }

  private static int decodeHexNibble(char c) {
    if (c >= '0' && c <= '9') {
      return c - '0';
    }
    if (c >= 'a' && c <= 'f') {
      return HEX_ALPHA_VALUE_BASE + (c - 'a');
    }
    return -1;
  }

  private static boolean parseHex64(String s, int offset, MutableParsedSpan out) {
    if (offset + W3C_HEX64_CHARS > s.length()) {
      return false;
    }
    long val = 0L;
    for (int i = 0; i < W3C_HEX64_CHARS; i++) {
      int nib = decodeHexNibble(s.charAt(offset + i));
      if (nib < 0) {
        return false;
      }
      val = (val << BITS_PER_HEX_NIBBLE) | nib;
    }
    out.parsedHex = val;
    return true;
  }

  private static long parsePositiveUint(String s, int start, int end) {
    if (start >= end) {
      return -1L;
    }
    long v = 0L;
    for (int i = start; i < end; i++) {
      char c = s.charAt(i);
      if (c < '0' || c > '9') {
        return -1L;
      }
      v = v * DECIMAL_RADIX + (c - '0');
    }
    return v;
  }

  private static int parseWireSpanLine(
      String line, TelemetryPolicyDefaults defaults, MutableParsedSpan out) {
    int len = line.length();
    if (len < MIN_WIRE_FRAME_CHARS
        || !line.startsWith(W3C_VERSION_PREFIX)
        || line.charAt(W3C_TRACE_SPAN_DASH_OFFSET) != '-'
        || line.charAt(W3C_SPAN_FLAGS_DASH_OFFSET) != '-'
        || line.charAt(W3C_HEADER_DELIMITER_OFFSET) != '|') {
      return ERR_MALFORMED_TRACEPARENT;
    }
    if (!parseHex64(line, W3C_TRACE_ID_HI_OFFSET, out)) {
      return ERR_MALFORMED_TRACEPARENT;
    }
    long traceHi = out.parsedHex;
    if (!parseHex64(line, W3C_TRACE_ID_LO_OFFSET, out)) {
      return ERR_MALFORMED_TRACEPARENT;
    }
    long traceLo = out.parsedHex;
    if (!parseHex64(line, W3C_SPAN_ID_OFFSET, out)) {
      return ERR_MALFORMED_TRACEPARENT;
    }
    long spanId = out.parsedHex;
    if ((traceHi == 0L && traceLo == 0L)
        || spanId == 0L
        || decodeHexNibble(line.charAt(W3C_FLAGS_HI_OFFSET)) < 0
        || decodeHexNibble(line.charAt(W3C_FLAGS_LO_OFFSET)) < 0) {
      return ERR_MALFORMED_TRACEPARENT;
    }

    int pos = W3C_FIELDS_START_OFFSET;
    int bar1 = line.indexOf('|', pos);
    if (bar1 < 0 || !line.startsWith("t=", pos)) {
      return ERR_INVALID_TENANT_FIELD;
    }
    long tenant = parsePositiveUint(line, pos + WIRE_KV_PREFIX_CHARS, bar1);
    if (tenant <= 0L) {
      return ERR_INVALID_TENANT_FIELD;
    }
    pos = bar1 + 1;

    int bar2 = line.indexOf('|', pos);
    if (bar2 < 0 || !line.startsWith("s=", pos)) {
      return ERR_INVALID_STATUS_FIELD;
    }
    long status = parsePositiveUint(line, pos + WIRE_KV_PREFIX_CHARS, bar2);
    if (status < HTTP_MIN_VALID_STATUS || status > HTTP_MAX_VALID_STATUS) {
      return ERR_INVALID_STATUS_FIELD;
    }
    pos = bar2 + 1;

    int bar3 = line.indexOf('|', pos);
    if (bar3 < 0 || !line.startsWith("d=", pos)) {
      return ERR_INVALID_DURATION_FIELD;
    }
    long dur = parsePositiveUint(line, pos + WIRE_KV_PREFIX_CHARS, bar3);
    if (dur < 0L || dur > defaults.maxWireDurationUs()) {
      return ERR_INVALID_DURATION_FIELD;
    }
    pos = bar3 + 1;

    int bar4 = line.indexOf('|', pos);
    if (bar4 < 0 || !line.startsWith("b=", pos)) {
      return ERR_INVALID_BYTES_OR_TARGET;
    }
    long reqBytes = parsePositiveUint(line, pos + WIRE_KV_PREFIX_CHARS, bar4);
    if (reqBytes < 0L || reqBytes > defaults.maxClampRequestBytes()) {
      return ERR_INVALID_BYTES_OR_TARGET;
    }
    pos = bar4 + 1;

    int bar5 = line.indexOf('|', pos);
    if (bar5 < 0 || !line.startsWith("r=", pos)) {
      return ERR_INVALID_BYTES_OR_TARGET;
    }
    long region = parsePositiveUint(line, pos + WIRE_KV_PREFIX_CHARS, bar5);
    if (region < 0L || region >= REGION_COUNT) {
      return ERR_INVALID_BYTES_OR_TARGET;
    }
    pos = bar5 + 1;

    int bar6 = line.indexOf('|', pos);
    int svcStart = pos + WIRE_SVC_PREFIX_CHARS;
    if (bar6 < 0 || !line.startsWith("svc=", pos) || svcStart >= bar6) {
      return ERR_INVALID_BYTES_OR_TARGET;
    }
    pos = bar6 + 1;

    if (pos >= len || line.charAt(pos) != '/') {
      return ERR_INVALID_BYTES_OR_TARGET;
    }
    out.traceIdLo = traceLo;
    out.tenantId = tenant;
    out.durationUs = (int) dur;
    out.requestBytes = (int) reqBytes;
    out.httpStatus = (int) status;
    out.regionId = (int) region;
    out.backingLine = line;
    out.serviceStart = svcStart;
    out.serviceEnd = bar6;
    out.rawTargetStart = pos;
    out.rawTargetEnd = len;
    return ERR_OK;
  }

  /** Thread-safe Layer 1 W3C wire line decoder interface. */
  public interface SpanWireParser {
    ParsedWireSpan parseOrThrow(String line) throws WireParseException;

    ParsedWireSpan parseOrThrowStackless(String line) throws StacklessWireParseException;

    RawParseOutcome parseSealed(String line);
  }

  /** Thread-safe Layer 2 tenant authorization and route SLO classifier. */
  public interface WireIngestUseCase {
    ValidatedWireSpan ingestOrThrow(String line) throws WireParseException;

    ValidatedWireSpan ingestOrThrowStackless(String line) throws StacklessWireParseException;

    ValidatedWireOutcome ingestSealed(String line);

    void ingestBatch(WireFrameSlice slice, WireIngestAccumulator acc);
  }

  /** Thread-safe Layer 3 frame envelope validator & use-case dispatcher. */
  public interface WireIngressController {
    ValidatedWireSpan handleOrThrow(String frame) throws WireParseException;

    ValidatedWireSpan handleOrThrowStackless(String frame) throws StacklessWireParseException;

    ValidatedWireOutcome handleSealed(String frame);

    void handleBatch(WireFrameSlice slice, WireIngestAccumulator acc);
  }

  private abstract static class BaseSpanWireParser implements SpanWireParser {
    private static final ThreadLocal<MutableParsedSpan> THREAD_SCRATCH =
        ThreadLocal.withInitial(MutableParsedSpan::new);
    private final TelemetryPolicyDefaults defaults;

    BaseSpanWireParser(TelemetryPolicyDefaults defaults) {
      this.defaults = defaults;
    }

    private static ParsedWireSpan toRecord(MutableParsedSpan scratch) {
      return new ParsedWireSpan(
          scratch.traceIdLo,
          scratch.tenantId,
          scratch.durationUs,
          scratch.requestBytes,
          scratch.httpStatus,
          scratch.regionId,
          scratch.backingLine,
          scratch.serviceStart,
          scratch.serviceEnd,
          scratch.rawTargetStart,
          scratch.rawTargetEnd);
    }

    @Override
    public ParsedWireSpan parseOrThrow(String line) throws WireParseException {
      MutableParsedSpan scratch = THREAD_SCRATCH.get();
      int err = parseWireSpanLine(line, defaults, scratch);
      if (err != ERR_OK) {
        throw new WireParseException(err);
      }
      return toRecord(scratch);
    }

    @Override
    public ParsedWireSpan parseOrThrowStackless(String line) throws StacklessWireParseException {
      MutableParsedSpan scratch = THREAD_SCRATCH.get();
      int err = parseWireSpanLine(line, defaults, scratch);
      if (err != ERR_OK) {
        throw new StacklessWireParseException(err);
      }
      return toRecord(scratch);
    }

    @Override
    public RawParseOutcome parseSealed(String line) {
      MutableParsedSpan scratch = THREAD_SCRATCH.get();
      int err = parseWireSpanLine(line, defaults, scratch);
      if (err != ERR_OK) {
        return new WireParseFailure(err);
      }
      return toRecord(scratch);
    }
  }

  private static final class EdgeParserA extends BaseSpanWireParser {
    EdgeParserA(TelemetryPolicyDefaults defaults) {
      super(defaults);
    }
  }

  private static final class EdgeParserB extends BaseSpanWireParser {
    EdgeParserB(TelemetryPolicyDefaults defaults) {
      super(defaults);
    }
  }

  private static final class EdgeParserC extends BaseSpanWireParser {
    EdgeParserC(TelemetryPolicyDefaults defaults) {
      super(defaults);
    }
  }

  private static final class ProductionWireIngestUseCase implements WireIngestUseCase {
    private static final ThreadLocal<RouteSlice> THREAD_SLICE =
        ThreadLocal.withInitial(RouteSlice::new);
    private final TelemetryPolicyCatalog catalog;
    private final SpanWireParser parser;

    ProductionWireIngestUseCase(TelemetryPolicyCatalog catalog, SpanWireParser parser) {
      this.catalog = catalog;
      this.parser = parser;
    }

    private ValidatedWireSpan authorizeOrNull(ParsedWireSpan p, RouteSlice lookupSlice) {
      TenantPolicy tenant = catalog.tenants.get(p.tenantId());
      if (tenant == null || !tenant.active()) {
        return null;
      }
      lookupSlice.resetString(p.backingLine(), p.serviceStart(), p.serviceEnd());
      Integer svcW = catalog.serviceWeightsBySlice.get(lookupSlice);
      int serviceWeight = svcW != null ? svcW : 0;
      return new ValidatedWireSpan(
          p.traceIdLo(),
          p.tenantId(),
          p.durationUs(),
          p.requestBytes(),
          p.httpStatus(),
          p.regionId(),
          tenant.rateMultiplierBps(),
          serviceWeight,
          p.backingLine(),
          p.serviceStart(),
          p.serviceEnd(),
          p.rawTargetStart(),
          p.rawTargetEnd());
    }

    @Override
    public ValidatedWireSpan ingestOrThrow(String line) throws WireParseException {
      ParsedWireSpan parsed = parser.parseOrThrow(line);
      ValidatedWireSpan valid = authorizeOrNull(parsed, THREAD_SLICE.get());
      if (valid == null) {
        throw new WireParseException(ERR_SUSPENDED_TENANT);
      }
      return valid;
    }

    @Override
    public ValidatedWireSpan ingestOrThrowStackless(String line)
        throws StacklessWireParseException {
      ParsedWireSpan parsed = parser.parseOrThrowStackless(line);
      ValidatedWireSpan valid = authorizeOrNull(parsed, THREAD_SLICE.get());
      if (valid == null) {
        throw new StacklessWireParseException(ERR_SUSPENDED_TENANT);
      }
      return valid;
    }

    @Override
    public ValidatedWireOutcome ingestSealed(String line) {
      return switch (parser.parseSealed(line)) {
        case WireParseFailure f -> f;
        case ParsedWireSpan parsed -> {
          ValidatedWireSpan valid = authorizeOrNull(parsed, THREAD_SLICE.get());
          yield valid != null ? valid : new WireParseFailure(ERR_SUSPENDED_TENANT);
        }
      };
    }

    @Override
    public void ingestBatch(WireFrameSlice slice, WireIngestAccumulator acc) {
      RouteSlice svcSlice = THREAD_SLICE.get();
      MutableParsedSpan scratch = BaseSpanWireParser.THREAD_SCRATCH.get();
      String[] lines = slice.lines();
      int end = slice.offset() + slice.length();
      int maxFrameBytes = catalog.defaults.maxWireFrameBytes();

      for (int i = slice.offset(); i < end; i++) {
        String frame = lines[i];
        if (frame.isEmpty() || frame.length() > maxFrameBytes) {
          acc.rejectedLines++;
          acc.errorCounts[ERR_EMPTY_OR_OVERSIZED_FRAME]++;
          continue;
        }
        int err = parseWireSpanLine(frame, catalog.defaults, scratch);
        if (err != ERR_OK) {
          acc.rejectedLines++;
          acc.errorCounts[err]++;
          continue;
        }
        TenantPolicy tenant = catalog.tenants.get(scratch.tenantId);
        if (tenant == null || !tenant.active()) {
          acc.rejectedLines++;
          acc.errorCounts[ERR_SUSPENDED_TENANT]++;
          continue;
        }
        svcSlice.resetString(scratch.backingLine, scratch.serviceStart, scratch.serviceEnd);
        Integer svcW = catalog.serviceWeightsBySlice.get(svcSlice);
        if (svcW != null && svcW < 0) {
          acc.rejectedLines++;
          continue;
        }
        acc.acceptedLines++;
        acc.totalDurationUs += scratch.durationUs;
        acc.totalRequestBytes += scratch.requestBytes;
        if (tenant.rateMultiplierBps() > BASIS_POINTS_SCALE) {
          acc.enterpriseLines++;
        }
      }
    }
  }

  private static final class ProductionWireIngressController implements WireIngressController {
    private final TelemetryPolicyCatalog catalog;
    private final WireIngestUseCase useCase;

    ProductionWireIngressController(TelemetryPolicyCatalog catalog, WireIngestUseCase useCase) {
      this.catalog = catalog;
      this.useCase = useCase;
    }

    @Override
    public ValidatedWireSpan handleOrThrow(String frame) throws WireParseException {
      if (frame.isEmpty() || frame.length() > catalog.defaults.maxWireFrameBytes()) {
        throw new WireParseException(ERR_EMPTY_OR_OVERSIZED_FRAME);
      }
      return useCase.ingestOrThrow(frame);
    }

    @Override
    public ValidatedWireSpan handleOrThrowStackless(String frame)
        throws StacklessWireParseException {
      if (frame.isEmpty() || frame.length() > catalog.defaults.maxWireFrameBytes()) {
        throw new StacklessWireParseException(ERR_EMPTY_OR_OVERSIZED_FRAME);
      }
      return useCase.ingestOrThrowStackless(frame);
    }

    @Override
    public ValidatedWireOutcome handleSealed(String frame) {
      if (frame.isEmpty() || frame.length() > catalog.defaults.maxWireFrameBytes()) {
        return new WireParseFailure(ERR_EMPTY_OR_OVERSIZED_FRAME);
      }
      return useCase.ingestSealed(frame);
    }

    @Override
    public void handleBatch(WireFrameSlice slice, WireIngestAccumulator acc) {
      useCase.ingestBatch(slice, acc);
    }
  }

  public static WireIngressController[] makePolymorphicIngressControllers(
      TelemetryPolicyCatalog catalog) {
    return new WireIngressController[] {
      new ProductionWireIngressController(
          catalog, new ProductionWireIngestUseCase(catalog, new EdgeParserA(catalog.defaults))),
      new ProductionWireIngressController(
          catalog, new ProductionWireIngestUseCase(catalog, new EdgeParserB(catalog.defaults))),
      new ProductionWireIngressController(
          catalog, new ProductionWireIngestUseCase(catalog, new EdgeParserC(catalog.defaults)))
    };
  }

  public static WireIngestSummary ingestWireExceptionsSlice(
      WireFrameSlice slice, WireIngressController[] controllers) {
    long accepted = 0;
    long rejected = 0;
    long enterprise = 0;
    long dur = 0;
    long bytes = 0;
    long[] errs = new long[WIRE_ERROR_CODE_COUNT];
    String[] lines = slice.lines();
    int end = slice.offset() + slice.length();
    int ctrlCount = controllers.length;
    for (int i = slice.offset(); i < end; i++) {
      try {
        ValidatedWireSpan s = controllers[i % ctrlCount].handleOrThrow(lines[i]);
        accepted++;
        dur += s.durationUs();
        bytes += s.requestBytes();
        if (s.tenantRateBps() > BASIS_POINTS_SCALE) {
          enterprise++;
        }
      } catch (WireParseException ex) {
        rejected++;
        errs[ex.errorCode()]++;
      }
    }
    return new WireIngestSummary(accepted, rejected, enterprise, dur, bytes, errs);
  }

  public static WireIngestSummary ingestWireStacklessSlice(
      WireFrameSlice slice, WireIngressController[] controllers) {
    long accepted = 0;
    long rejected = 0;
    long enterprise = 0;
    long dur = 0;
    long bytes = 0;
    long[] errs = new long[WIRE_ERROR_CODE_COUNT];
    String[] lines = slice.lines();
    int end = slice.offset() + slice.length();
    int ctrlCount = controllers.length;
    for (int i = slice.offset(); i < end; i++) {
      try {
        ValidatedWireSpan s = controllers[i % ctrlCount].handleOrThrowStackless(lines[i]);
        accepted++;
        dur += s.durationUs();
        bytes += s.requestBytes();
        if (s.tenantRateBps() > BASIS_POINTS_SCALE) {
          enterprise++;
        }
      } catch (StacklessWireParseException ex) {
        rejected++;
        errs[ex.errorCode()]++;
      }
    }
    return new WireIngestSummary(accepted, rejected, enterprise, dur, bytes, errs);
  }

  public static WireIngestSummary ingestWireSealedSlice(
      WireFrameSlice slice, WireIngressController[] controllers) {
    long accepted = 0;
    long rejected = 0;
    long enterprise = 0;
    long dur = 0;
    long bytes = 0;
    long[] errs = new long[WIRE_ERROR_CODE_COUNT];
    String[] lines = slice.lines();
    int end = slice.offset() + slice.length();
    int ctrlCount = controllers.length;
    for (int i = slice.offset(); i < end; i++) {
      switch (controllers[i % ctrlCount].handleSealed(lines[i])) {
        case ValidatedWireSpan s -> {
          accepted++;
          dur += s.durationUs();
          bytes += s.requestBytes();
          if (s.tenantRateBps() > BASIS_POINTS_SCALE) {
            enterprise++;
          }
        }
        case WireParseFailure f -> {
          rejected++;
          errs[f.errorCode()]++;
        }
      }
    }
    return new WireIngestSummary(accepted, rejected, enterprise, dur, bytes, errs);
  }

  public static WireIngestSummary ingestWireBatchSlice(
      WireFrameSlice slice, WireIngressController[] controllers) {
    WireIngestAccumulator acc = new WireIngestAccumulator();
    String[] lines = slice.lines();
    int offset = slice.offset();
    int end = offset + slice.length();
    int chunkIdx = offset / SPAN_BATCH_SIZE;
    int ctrlCount = controllers.length;
    while (offset < end) {
      int chunk = Math.min(SPAN_BATCH_SIZE, end - offset);
      controllers[chunkIdx % ctrlCount].handleBatch(new WireFrameSlice(lines, offset, chunk), acc);
      offset += chunk;
      chunkIdx++;
    }
    return new WireIngestSummary(
        acc.acceptedLines,
        acc.rejectedLines,
        acc.enterpriseLines,
        acc.totalDurationUs,
        acc.totalRequestBytes,
        acc.errorCounts);
  }

  public static WireIngestSummary mergeWireSummaries(WireIngestSummary[] parts) {
    long accepted = 0;
    long rejected = 0;
    long enterprise = 0;
    long dur = 0;
    long bytes = 0;
    long[] errs = new long[WIRE_ERROR_CODE_COUNT];
    for (WireIngestSummary p : parts) {
      if (p == null) {
        continue;
      }
      accepted += p.acceptedLines();
      rejected += p.rejectedLines();
      enterprise += p.enterpriseLines();
      dur += p.totalDurationUs();
      bytes += p.totalRequestBytes();
      for (int i = 0; i < WIRE_ERROR_CODE_COUNT; i++) {
        errs[i] += p.errorCounts()[i];
      }
    }
    return new WireIngestSummary(accepted, rejected, enterprise, dur, bytes, errs);
  }

  private static String formatHex64(long val) {
    char[] buf = new char[W3C_HEX64_CHARS];
    for (int i = W3C_HEX64_CHARS - 1; i >= 0; i--) {
      buf[i] = HEX_CHARS[(int) (val & HEX_NIBBLE_MASK)];
      val >>>= BITS_PER_HEX_NIBBLE;
    }
    return new String(buf);
  }

  /** Builds a multi-million-line Zipfian serialized W3C wire dataset matching C++. */
  public static String[] buildAgedWireLineDataset(WireDatasetOptions options) {
    String[] lines = new String[options.count()];
    String[] churnRing = new String[WIRE_HEAP_AGING_RING_SIZE];
    int churnMask = WIRE_HEAP_AGING_RING_SIZE - 1;
    long state = options.seed();

    for (int i = 0; i < options.count(); i++) {
      state += SPLITMIX_GAMMA;
      long r1 = splitMix64(state);
      state += SPLITMIX_GAMMA;
      long r2 = splitMix64(state);

      churnRing[(i * WIRE_HEAP_AGING_STRIDE) & churnMask] =
          new String(
              new byte[WIRE_HEAP_AGING_MIN_BYTES + (int) (r1 & WIRE_HEAP_AGING_EXTRA_MASK)],
              StandardCharsets.US_ASCII);

      String traceHi = formatHex64(r1 | NON_ZERO_TRACE_HI_TAG);
      String traceLo = formatHex64(r2 | NON_ZERO_TRACE_LO_TAG);
      String spanHex = formatHex64((r1 ^ r2) | NON_ZERO_SPAN_ID_TAG);

      long tenant = selectZipfianTenant(r1);
      if ((tenant % SUSPENDED_TENANT_MODULUS) == 0L) {
        tenant = FALLBACK_ACTIVE_TENANT_ID;
      }
      int durUs = MIN_WIRE_DURATION_US + (int) Long.remainderUnsigned(r2, WIRE_DURATION_RANGE_US);
      int bytes =
          MIN_SPAN_REQUEST_BYTES
              + (int)
                  Long.remainderUnsigned(r1 >>> WIRE_BYTES_PRNG_SHIFT, WIRE_REQUEST_BYTES_RANGE);
      int regionId = (int) ((r1 >>> REGION_PRNG_SHIFT) & REGION_INDEX_MASK);
      String service = SERVICE_NAMES[(int) ((r2 >>> SERVICE_PRNG_SHIFT) & SERVICE_DICTIONARY_MASK)];
      String target = HTTP_TARGETS[selectSkewedTargetIndex(r1)];

      long slot =
          Long.remainderUnsigned(
              (long) i * ERROR_SCHEDULE_PRIME_MUL + ERROR_SCHEDULE_PRIME_ADD, BASIS_POINTS_SCALE);
      if (options.errorBps() > 0 && slot < options.errorBps()) {
        switch (i & WIRE_FAULT_KIND_MASK) {
          case 0 -> {
            char[] badLo = traceLo.toCharArray();
            badLo[CORRUPT_HEX_CHAR_INDEX] = 'z';
            lines[i] =
                W3C_VERSION_PREFIX
                    + traceHi
                    + new String(badLo)
                    + "-"
                    + spanHex
                    + "-01|t="
                    + tenant
                    + "|s="
                    + HTTP_STATUS_OK
                    + "|d="
                    + durUs
                    + "|b="
                    + bytes
                    + "|r="
                    + regionId
                    + "|svc="
                    + service
                    + "|"
                    + target;
          }
          case 1 ->
              lines[i] =
                  W3C_VERSION_PREFIX
                      + traceHi
                      + traceLo
                      + "-"
                      + spanHex
                      + "-01|t="
                      + tenant
                      + "|s=999|d="
                      + durUs
                      + "|b="
                      + bytes
                      + "|r="
                      + regionId
                      + "|svc="
                      + service
                      + "|"
                      + target;
          case 2 ->
              lines[i] =
                  W3C_VERSION_PREFIX
                      + traceHi
                      + traceLo
                      + "-"
                      + spanHex
                      + "-01|t="
                      + tenant
                      + "|s="
                      + HTTP_STATUS_OK
                      + "|d=-45|b="
                      + bytes
                      + "|r="
                      + regionId
                      + "|svc="
                      + service
                      + "|"
                      + target;
          default ->
              lines[i] =
                  W3C_VERSION_PREFIX
                      + traceHi
                      + traceLo
                      + "-"
                      + spanHex
                      + "-01|t="
                      + SUSPENDED_TENANT_MODULUS
                      + "|s="
                      + HTTP_STATUS_OK
                      + "|d="
                      + durUs
                      + "|b="
                      + bytes
                      + "|r="
                      + regionId
                      + "|svc="
                      + service
                      + "|"
                      + target;
        }
      } else {
        lines[i] =
            W3C_VERSION_PREFIX
                + traceHi
                + traceLo
                + "-"
                + spanHex
                + "-01|t="
                + tenant
                + "|s="
                + HTTP_STATUS_OK
                + "|d="
                + durUs
                + "|b="
                + bytes
                + "|r="
                + regionId
                + "|svc="
                + service
                + "|"
                + target;
      }
    }
    return lines;
  }

  /** Convenience overload delegating to {@link #buildAgedWireLineDataset(WireDatasetOptions)}. */
  public static String[] buildAgedWireLineDataset(int count, int errorBps, long seed) {
    return buildAgedWireLineDataset(new WireDatasetOptions(count, errorBps, seed));
  }

  /** Serializes one {@link RawTelemetrySpan} into a W3C {@code traceparent} UTF-8 wire frame. */
  public static String serializeSpanToW3cWireFrame(RawTelemetrySpan span) {
    String traceHi = formatHex64(span.timestampNs() | NON_ZERO_TRACE_HI_TAG);
    String traceLo = formatHex64(span.traceIdLo() != 0L ? span.traceIdLo() : NON_ZERO_TRACE_LO_TAG);
    String spanHex = formatHex64((span.traceIdLo() ^ span.tenantId()) | NON_ZERO_SPAN_ID_TAG);
    return W3C_VERSION_PREFIX
        + traceHi
        + traceLo
        + "-"
        + spanHex
        + "-01|t="
        + span.tenantId()
        + "|s="
        + span.httpStatus()
        + "|d="
        + span.durationUs()
        + "|b="
        + span.requestBytes()
        + "|r="
        + (span.regionId() & REGION_INDEX_MASK)
        + "|svc="
        + span.serviceName()
        + "|"
        + span.httpTarget();
  }

  private static byte resolveChunkServiceSlot(
      ColumnarSpanChunk chunk, int[] dictUsedRef, String backing, int start, int end) {
    int used = dictUsedRef[0];
    int len = end - start;
    for (int d = 0; d < used; d++) {
      String entry = chunk.serviceDictionary[d];
      if (entry.length() == len && backing.regionMatches(start, entry, 0, len)) {
        return (byte) d;
      }
    }
    if (used < SERVICE_DICTIONARY_SIZE) {
      int slot = used;
      chunk.serviceDictionary[slot] = backing.substring(start, end);
      dictUsedRef[0] = used + 1;
      return (byte) slot;
    }
    return 0;
  }

  /**
   * Executes the complete unified API trace collector end to end: validates raw W3C wire frames
   * through the 3-layer {@link WireIngressController} using Java 25 {@code sealed} outcomes, packs
   * accepted spans into {@code 1,024}-span {@link ColumnarSpanChunk}s, and executes all 4 decoupled
   * {@link BatchSpanStage} plugins into {@link PipelineMetricsSnapshot}.
   */
  public static EndToEndCollectorReport executeEndToEndWireCollector(
      WireFrameSlice wireFrames,
      WireIngressController ingressController,
      List<BatchSpanStage> pipelineStages) {
    long accepted = 0;
    long rejected = 0;
    long enterprise = 0;
    long totalDur = 0;
    long totalBytes = 0;
    long[] errCounts = new long[WIRE_ERROR_CODE_COUNT];

    ColumnarSpanChunk chunk = new ColumnarSpanChunk();
    byte[] scratchArena = new byte[SPAN_BATCH_SIZE * SCRATCH_ARENA_BYTES_PER_ROW];
    int arenaCursor = 0;
    int[] dictUsed = {0};
    chunk.httpTargetOffsets[0] = 0;
    ColumnarSpanChunk[] singleChunkHolder = {chunk};
    ChunkSlice singleChunkSlice = new ChunkSlice(singleChunkHolder, 0, 1);

    long pipeAccepted = 0;
    long pipeRedacted = 0;
    long pipeBreaches = 0;
    long pipeCritBytes = 0;
    long pipeUnits = 0;
    long[] pipeHist = new long[HISTOGRAM_BUCKETS];

    String[] lines = wireFrames.lines();
    int end = wireFrames.offset() + wireFrames.length();
    for (int i = wireFrames.offset(); i < end; i++) {
      switch (ingressController.handleSealed(lines[i])) {
        case WireParseFailure f -> {
          rejected++;
          errCounts[f.errorCode()]++;
        }
        case ValidatedWireSpan valid -> {
          accepted++;
          totalDur += valid.durationUs();
          totalBytes += valid.requestBytes();
          if (valid.tenantRateBps() > BASIS_POINTS_SCALE) {
            enterprise++;
          }

          int targetLen = valid.rawTargetEnd() - valid.rawTargetStart();
          if (arenaCursor + targetLen > scratchArena.length) {
            scratchArena =
                Arrays.copyOf(
                    scratchArena, Math.max(scratchArena.length * 2, arenaCursor + targetLen));
          }
          String backing = valid.backingLine();
          for (int k = 0; k < targetLen; k++) {
            scratchArena[arenaCursor + k] = (byte) backing.charAt(valid.rawTargetStart() + k);
          }
          int idx = chunk.count;
          chunk.timestampNs[idx] = 0L;
          chunk.tenantId[idx] = valid.tenantId();
          chunk.traceIdLo[idx] = valid.traceIdLo();
          chunk.durationUs[idx] = valid.durationUs();
          chunk.requestBytes[idx] = valid.requestBytes();
          chunk.httpStatus[idx] = (short) valid.httpStatus();
          chunk.regionId[idx] = (short) valid.regionId();
          arenaCursor += targetLen;
          chunk.httpTargetOffsets[idx + 1] = arenaCursor;
          chunk.serviceDictId[idx] =
              resolveChunkServiceSlot(
                  chunk, dictUsed, backing, valid.serviceStart(), valid.serviceEnd());
          chunk.count = idx + 1;

          if (chunk.count == SPAN_BATCH_SIZE) {
            chunk.httpTargetArena = scratchArena;
            PipelineMetricsSnapshot part =
                executeColumnarBatchSlice(singleChunkSlice, pipelineStages);
            pipeAccepted += part.acceptedSpans();
            pipeRedacted += part.redactedRoutes();
            pipeBreaches += part.sloBreaches();
            pipeCritBytes += part.criticalRequestBytes();
            pipeUnits += part.totalBillableUnits();
            for (int b = 0; b < HISTOGRAM_BUCKETS; b++) {
              pipeHist[b] += part.histogram()[b];
            }
            chunk.count = 0;
            arenaCursor = 0;
            chunk.httpTargetOffsets[0] = 0;
            Arrays.fill(chunk.serviceDictionary, null);
            dictUsed[0] = 0;
          }
        }
      }
    }

    if (chunk.count > 0) {
      chunk.httpTargetArena = scratchArena;
      PipelineMetricsSnapshot part = executeColumnarBatchSlice(singleChunkSlice, pipelineStages);
      pipeAccepted += part.acceptedSpans();
      pipeRedacted += part.redactedRoutes();
      pipeBreaches += part.sloBreaches();
      pipeCritBytes += part.criticalRequestBytes();
      pipeUnits += part.totalBillableUnits();
      for (int b = 0; b < HISTOGRAM_BUCKETS; b++) {
        pipeHist[b] += part.histogram()[b];
      }
    }

    return new EndToEndCollectorReport(
        new WireIngestSummary(accepted, rejected, enterprise, totalDur, totalBytes, errCounts),
        new PipelineMetricsSnapshot(
            pipeAccepted, pipeRedacted, pipeBreaches, pipeCritBytes, pipeUnits, pipeHist));
  }

  // ===========================================================================
  // 16-Core Node Benchmark Harness (Throughput, Task p99, Live & Requested GB)
  // ===========================================================================

  @FunctionalInterface
  private interface TaskCallback {
    void runTask(int taskId, int workerId);
  }

  private record WaveRunnerPool(
      ExecutorService pool, int workerCount, long[] workerThreadIds, ThreadMXBean tmx) {}

  private record WaveWorkload(int numTasks, long totalItems) {}

  private record WaveMeasurement(
      double wallMs, double throughputMps, double p50TaskMs, double p99TaskMs, double reqRamMb) {}

  private static long measureLiveHeapBytes() {
    for (int i = 0; i < GC_SETTLE_PASSES; i++) {
      System.gc();
      try {
        Thread.sleep(GC_SETTLE_SLEEP_MS);
      } catch (InterruptedException e) {
        Thread.currentThread().interrupt();
      }
    }
    Runtime rt = Runtime.getRuntime();
    return rt.totalMemory() - rt.freeMemory();
  }

  private static long totalGcPauseMs() {
    long total = 0;
    for (GarbageCollectorMXBean gc : ManagementFactory.getGarbageCollectorMXBeans()) {
      long t = gc.getCollectionTime();
      if (t > 0) {
        total += t;
      }
    }
    return total;
  }

  private static long sumWorkerAllocatedBytes(ThreadMXBean tmx, long[] workerIds) {
    if (tmx == null || !tmx.isThreadAllocatedMemorySupported()) {
      return 0L;
    }
    long[] bytes = tmx.getThreadAllocatedBytes(workerIds);
    long sum = 0L;
    for (long b : bytes) {
      if (b > 0) {
        sum += b;
      }
    }
    return sum;
  }

  private static WaveMeasurement runParallelWave(
      WaveRunnerPool runner, WaveWorkload workload, TaskCallback callback) {
    int numTasks = workload.numTasks();
    AtomicInteger nextTask = new AtomicInteger(0);
    long[] taskLatenciesNs = new long[numTasks];
    CountDownLatch done = new CountDownLatch(runner.workerCount());

    long allocBefore = sumWorkerAllocatedBytes(runner.tmx(), runner.workerThreadIds());
    long t0 = System.nanoTime();

    for (int w = 0; w < runner.workerCount(); w++) {
      final int workerId = w;
      runner
          .pool()
          .execute(
              () -> {
                try {
                  while (true) {
                    int tid = nextTask.getAndIncrement();
                    if (tid >= numTasks) {
                      break;
                    }
                    long s0 = System.nanoTime();
                    callback.runTask(tid, workerId);
                    taskLatenciesNs[tid] = System.nanoTime() - s0;
                  }
                } finally {
                  done.countDown();
                }
              });
    }

    try {
      done.await();
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
    }
    long wallNs = System.nanoTime() - t0;
    long allocAfter = sumWorkerAllocatedBytes(runner.tmx(), runner.workerThreadIds());

    Arrays.sort(taskLatenciesNs);
    double p50Ms = taskLatenciesNs[numTasks / 2] / NANOS_PER_MILLISECOND;
    double p99Ms =
        taskLatenciesNs[
                Math.min(
                    numTasks - 1, (numTasks * P99_PERCENTILE_NUMERATOR) / PERCENTILE_DENOMINATOR)]
            / NANOS_PER_MILLISECOND;
    double wallMs = wallNs / NANOS_PER_MILLISECOND;
    double mps = (workload.totalItems() / ITEMS_PER_MILLION) / (wallNs / NANOS_PER_SECOND);
    double reqMb = Math.max(0L, allocAfter - allocBefore) / BYTES_PER_MIB;
    return new WaveMeasurement(wallMs, mps, p50Ms, p99Ms, reqMb);
  }

  private static double median(double[] vals) {
    double[] copy = Arrays.copyOf(vals, vals.length);
    Arrays.sort(copy);
    return copy[copy.length / 2];
  }

  private static double max(double[] vals) {
    double m = 0.0;
    for (double v : vals) {
      if (v > m) {
        m = v;
      }
    }
    return m;
  }

  private static volatile long blackholeSink;

  public static void main(String[] args) {
    TelemetryPolicyCatalog catalog = buildProductionPolicyCatalog();
    List<ValueSpanStage> valStages = makeValueSpanPipeline(catalog);
    List<ViewSpanStage> viewStages = makeViewSpanPipeline(catalog);
    List<BatchSpanStage> batchStages = makeBatchSpanPipeline(catalog);

    ThreadMXBean tmx = ManagementFactory.getPlatformMXBean(ThreadMXBean.class);
    if (tmx != null && tmx.isThreadAllocatedMemorySupported()) {
      tmx.setThreadAllocatedMemoryEnabled(true);
    }

    ExecutorService pool = Executors.newFixedThreadPool(NODE_WORKER_THREADS);
    long[] workerIds = new long[NODE_WORKER_THREADS];
    CountDownLatch idLatch = new CountDownLatch(NODE_WORKER_THREADS);
    CountDownLatch holdLatch = new CountDownLatch(1);
    for (int w = 0; w < NODE_WORKER_THREADS; w++) {
      final int slot = w;
      pool.execute(
          () -> {
            workerIds[slot] = Thread.currentThread().threadId();
            idLatch.countDown();
            try {
              holdLatch.await();
            } catch (InterruptedException e) {
              Thread.currentThread().interrupt();
            }
          });
    }
    try {
      idLatch.await();
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
    }
    holdLatch.countDown();

    WaveRunnerPool runner = new WaveRunnerPool(pool, NODE_WORKER_THREADS, workerIds, tmx);

    try {
      boolean runSpans = true;
      boolean runWire = true;
      for (String arg : args) {
        if ("--spans-only".equals(arg)) {
          runWire = false;
        } else if ("--wire-only".equals(arg)) {
          runSpans = false;
        }
      }

      if (runSpans) {
        int numSpanTasks =
            (SCALE_SPAN_COUNT + PARALLEL_TASK_SPAN_SLICE - 1) / PARALLEL_TASK_SPAN_SLICE;
        WaveWorkload spanWorkload = new WaveWorkload(numSpanTasks, SCALE_SPAN_COUNT);
        int warmupWaves = 3;
        int measuredWaves = 9;

        double rowLiveMb;
        double[] monoMps = new double[measuredWaves];
        double[] monoWall = new double[measuredWaves];
        double[] monoP99 = new double[measuredWaves];
        double[] monoReqMb = new double[measuredWaves];
        PipelineMetricsSnapshot snapMono = null;
        long gcMonoMs;

        double[] valMps = new double[measuredWaves];
        double[] valWall = new double[measuredWaves];
        double[] valP99 = new double[measuredWaves];
        double[] valReqMb = new double[measuredWaves];
        PipelineMetricsSnapshot snapVal = null;
        long gcValMs;

        double[] viewMps = new double[measuredWaves];
        double[] viewWall = new double[measuredWaves];
        double[] viewP99 = new double[measuredWaves];
        double[] viewReqMb = new double[measuredWaves];
        PipelineMetricsSnapshot snapView = null;
        long gcViewMs;

        double[] rbatchMps = new double[measuredWaves];
        double[] rbatchWall = new double[measuredWaves];
        double[] rbatchP99 = new double[measuredWaves];
        double[] rbatchReqMb = new double[measuredWaves];
        PipelineMetricsSnapshot snapRowBatch = null;

        {
          long baseHeap = measureLiveHeapBytes();
          final RawTelemetrySpan[] rowSpans =
              buildAgedSpanDataset(SCALE_SPAN_COUNT, DEFAULT_SPAN_DATASET_SEED);
          long rowLiveBytes = Math.max(0L, measureLiveHeapBytes() - baseHeap);
          rowLiveMb = rowSpans.length > 0 ? rowLiveBytes / BYTES_PER_MIB : 0.0;

          for (int w = 0; w < warmupWaves; w++) {
            PipelineMetricsSnapshot[] parts = new PipelineMetricsSnapshot[numSpanTasks];
            runParallelWave(
                runner,
                spanWorkload,
                (tid, wid) -> {
                  int st = tid * PARALLEL_TASK_SPAN_SLICE;
                  int ln = Math.min(PARALLEL_TASK_SPAN_SLICE, SCALE_SPAN_COUNT - st);
                  parts[tid] = executeFusedMonolithSlice(new SpanSlice(rowSpans, st, ln), catalog);
                });
            blackholeSink ^= mergeSnapshots(parts).totalBillableUnits();

            runParallelWave(
                runner,
                spanWorkload,
                (tid, wid) -> {
                  int st = tid * PARALLEL_TASK_SPAN_SLICE;
                  int ln = Math.min(PARALLEL_TASK_SPAN_SLICE, SCALE_SPAN_COUNT - st);
                  parts[tid] = executeValueSpanSlice(new SpanSlice(rowSpans, st, ln), valStages);
                });
            blackholeSink ^= mergeSnapshots(parts).totalBillableUnits();

            runParallelWave(
                runner,
                spanWorkload,
                (tid, wid) -> {
                  int st = tid * PARALLEL_TASK_SPAN_SLICE;
                  int ln = Math.min(PARALLEL_TASK_SPAN_SLICE, SCALE_SPAN_COUNT - st);
                  parts[tid] = executeViewSpanSlice(new SpanSlice(rowSpans, st, ln), viewStages);
                });
            blackholeSink ^= mergeSnapshots(parts).totalBillableUnits();

            runParallelWave(
                runner,
                spanWorkload,
                (tid, wid) -> {
                  int st = tid * PARALLEL_TASK_SPAN_SLICE;
                  int ln = Math.min(PARALLEL_TASK_SPAN_SLICE, SCALE_SPAN_COUNT - st);
                  parts[tid] = executeRowBatchSlice(new SpanSlice(rowSpans, st, ln), batchStages);
                });
            blackholeSink ^= mergeSnapshots(parts).totalBillableUnits();
          }

          System.gc();

          long gcBeforeMono = totalGcPauseMs();
          for (int i = 0; i < measuredWaves; i++) {
            PipelineMetricsSnapshot[] parts = new PipelineMetricsSnapshot[numSpanTasks];
            WaveMeasurement wm =
                runParallelWave(
                    runner,
                    spanWorkload,
                    (tid, wid) -> {
                      int st = tid * PARALLEL_TASK_SPAN_SLICE;
                      int ln = Math.min(PARALLEL_TASK_SPAN_SLICE, SCALE_SPAN_COUNT - st);
                      parts[tid] =
                          executeFusedMonolithSlice(new SpanSlice(rowSpans, st, ln), catalog);
                    });
            monoWall[i] = wm.wallMs();
            monoMps[i] = wm.throughputMps();
            monoP99[i] = wm.p99TaskMs();
            monoReqMb[i] = wm.reqRamMb();
            if (i == 0) {
              snapMono = mergeSnapshots(parts);
            }
          }
          gcMonoMs = totalGcPauseMs() - gcBeforeMono;

          System.gc();
          long gcBeforeVal = totalGcPauseMs();
          for (int i = 0; i < measuredWaves; i++) {
            PipelineMetricsSnapshot[] parts = new PipelineMetricsSnapshot[numSpanTasks];
            WaveMeasurement wm =
                runParallelWave(
                    runner,
                    spanWorkload,
                    (tid, wid) -> {
                      int st = tid * PARALLEL_TASK_SPAN_SLICE;
                      int ln = Math.min(PARALLEL_TASK_SPAN_SLICE, SCALE_SPAN_COUNT - st);
                      parts[tid] =
                          executeValueSpanSlice(new SpanSlice(rowSpans, st, ln), valStages);
                    });
            valWall[i] = wm.wallMs();
            valMps[i] = wm.throughputMps();
            valP99[i] = wm.p99TaskMs();
            valReqMb[i] = wm.reqRamMb();
            if (i == 0) {
              snapVal = mergeSnapshots(parts);
            }
          }
          gcValMs = totalGcPauseMs() - gcBeforeVal;

          System.gc();
          long gcBeforeView = totalGcPauseMs();
          for (int i = 0; i < measuredWaves; i++) {
            PipelineMetricsSnapshot[] parts = new PipelineMetricsSnapshot[numSpanTasks];
            WaveMeasurement wm =
                runParallelWave(
                    runner,
                    spanWorkload,
                    (tid, wid) -> {
                      int st = tid * PARALLEL_TASK_SPAN_SLICE;
                      int ln = Math.min(PARALLEL_TASK_SPAN_SLICE, SCALE_SPAN_COUNT - st);
                      parts[tid] =
                          executeViewSpanSlice(new SpanSlice(rowSpans, st, ln), viewStages);
                    });
            viewWall[i] = wm.wallMs();
            viewMps[i] = wm.throughputMps();
            viewP99[i] = wm.p99TaskMs();
            viewReqMb[i] = wm.reqRamMb();
            if (i == 0) {
              snapView = mergeSnapshots(parts);
            }
          }
          gcViewMs = totalGcPauseMs() - gcBeforeView;

          System.gc();
          for (int i = 0; i < measuredWaves; i++) {
            PipelineMetricsSnapshot[] parts = new PipelineMetricsSnapshot[numSpanTasks];
            WaveMeasurement wm =
                runParallelWave(
                    runner,
                    spanWorkload,
                    (tid, wid) -> {
                      int st = tid * PARALLEL_TASK_SPAN_SLICE;
                      int ln = Math.min(PARALLEL_TASK_SPAN_SLICE, SCALE_SPAN_COUNT - st);
                      parts[tid] =
                          executeRowBatchSlice(new SpanSlice(rowSpans, st, ln), batchStages);
                    });
            rbatchWall[i] = wm.wallMs();
            rbatchMps[i] = wm.throughputMps();
            rbatchP99[i] = wm.p99TaskMs();
            rbatchReqMb[i] = wm.reqRamMb();
            if (i == 0) {
              snapRowBatch = mergeSnapshots(parts);
            }
          }
        }

        double colLiveMb;
        double[] cbatchMps = new double[measuredWaves];
        double[] cbatchWall = new double[measuredWaves];
        double[] cbatchP99 = new double[measuredWaves];
        double[] cbatchReqMb = new double[measuredWaves];
        PipelineMetricsSnapshot snapColBatch = null;
        long gcColMs;

        {
          long baseBeforeCol = measureLiveHeapBytes();
          final ColumnarSpanChunk[] colChunks =
              buildColumnarSpanDataset(SCALE_SPAN_COUNT, DEFAULT_SPAN_DATASET_SEED);
          long colLiveBytes = Math.max(0L, measureLiveHeapBytes() - baseBeforeCol);
          colLiveMb = colChunks.length > 0 ? colLiveBytes / BYTES_PER_MIB : 0.0;

          int chunksPerTask = PARALLEL_TASK_SPAN_SLICE / SPAN_BATCH_SIZE;
          int numColTasks = (colChunks.length + chunksPerTask - 1) / chunksPerTask;
          WaveWorkload colWorkload = new WaveWorkload(numColTasks, SCALE_SPAN_COUNT);

          for (int w = 0; w < warmupWaves; w++) {
            PipelineMetricsSnapshot[] parts = new PipelineMetricsSnapshot[numColTasks];
            runParallelWave(
                runner,
                colWorkload,
                (tid, wid) -> {
                  int st = tid * chunksPerTask;
                  int ln = Math.min(chunksPerTask, colChunks.length - st);
                  parts[tid] =
                      executeColumnarBatchSlice(new ChunkSlice(colChunks, st, ln), batchStages);
                });
            blackholeSink ^= mergeSnapshots(parts).totalBillableUnits();
          }
          System.gc();

          long gcBeforeCol = totalGcPauseMs();
          for (int i = 0; i < measuredWaves; i++) {
            PipelineMetricsSnapshot[] parts = new PipelineMetricsSnapshot[numColTasks];
            WaveMeasurement wm =
                runParallelWave(
                    runner,
                    colWorkload,
                    (tid, wid) -> {
                      int st = tid * chunksPerTask;
                      int ln = Math.min(chunksPerTask, colChunks.length - st);
                      parts[tid] =
                          executeColumnarBatchSlice(new ChunkSlice(colChunks, st, ln), batchStages);
                    });
            cbatchWall[i] = wm.wallMs();
            cbatchMps[i] = wm.throughputMps();
            cbatchP99[i] = wm.p99TaskMs();
            cbatchReqMb[i] = wm.reqRamMb();
            if (i == 0) {
              snapColBatch = mergeSnapshots(parts);
            }
          }
          gcColMs = totalGcPauseMs() - gcBeforeCol;
        }

        boolean parityAll =
            snapMono.equals(snapVal)
                && snapVal.equals(snapView)
                && snapView.equals(snapRowBatch)
                && snapRowBatch.equals(snapColBatch);

        System.out.printf(
            "=== JAVA 25 LTS 16-CORE SCALE SUITE: %,d SPANS (9 WAVES = %,dM SPANS) ===%n"
                + "  Golden Parity: %s (accepted=%,d | redacted=%,d | breaches=%,d | units=%,d)%n"
                + "  Live Heap RAM: Row Objects (41.9M objs) = %7.1f MB | Columnar Chunks = %7.1f"
                + " MB (Saved %.1f MB!)%n"
                + "  [1] FusedMonolith_OwnedDto    : %6.1f M spans/s | wave %6.1f ms | task p99"
                + " %6.2f ms (worst %6.2f ms) | ReqRAM %6.1f MB/wave | GC %3d ms%n"
                + "  [2] Modular4Stage_ValueDto    : %6.1f M spans/s | wave %6.1f ms | task p99"
                + " %6.2f ms (worst %6.2f ms) | ReqRAM %6.1f MB/wave | GC %3d ms%n"
                + "  [3] Modular4Stage_BorrowedView: %6.1f M spans/s | wave %6.1f ms | task p99"
                + " %6.2f ms (worst %6.2f ms) | ReqRAM %6.1f MB/wave | GC %3d ms%n"
                + "  [4] Modular4Stage_RowBatch1024: %6.1f M spans/s | wave %6.1f ms | task p99"
                + " %6.2f ms (worst %6.2f ms) | ReqRAM %6.1f MB/wave%n"
                + "  [5] Modular4Stage_Columnar1024: %6.1f M spans/s | wave %6.1f ms | task p99"
                + " %6.2f ms (worst %6.2f ms) | ReqRAM %6.1f MB/wave | GC %3d ms%n%n",
            SCALE_SPAN_COUNT,
            (SCALE_SPAN_COUNT * (long) measuredWaves) / (long) ITEMS_PER_MILLION,
            parityAll ? "PASS" : "FAIL",
            snapColBatch.acceptedSpans(),
            snapColBatch.redactedRoutes(),
            snapColBatch.sloBreaches(),
            snapColBatch.totalBillableUnits(),
            rowLiveMb,
            colLiveMb,
            rowLiveMb - colLiveMb,
            median(monoMps),
            median(monoWall),
            median(monoP99),
            max(monoP99),
            median(monoReqMb),
            gcMonoMs,
            median(valMps),
            median(valWall),
            median(valP99),
            max(valP99),
            median(valReqMb),
            gcValMs,
            median(viewMps),
            median(viewWall),
            median(viewP99),
            max(viewP99),
            median(viewReqMb),
            gcViewMs,
            median(rbatchMps),
            median(rbatchWall),
            median(rbatchP99),
            max(rbatchP99),
            median(rbatchReqMb),
            median(cbatchMps),
            median(cbatchWall),
            median(cbatchP99),
            max(cbatchP99),
            median(cbatchReqMb),
            gcColMs);

        System.gc();
      }

      if (runWire) {
        // Story 3: 4.19 Million W3C Wire Lines Across 16 Physical Cores
        System.out.printf(
            "=== JAVA 25 LTS 16-CORE W3C WIRE INGRESS: %,d FRAMES ACROSS 3 LAYERS ===%n",
            SCALE_WIRE_COUNT);
        WireIngressController[] controllers = makePolymorphicIngressControllers(catalog);
        int numWireTasks =
            (SCALE_WIRE_COUNT + PARALLEL_WIRE_TASK_SLICE - 1) / PARALLEL_WIRE_TASK_SLICE;
        WaveWorkload wireWorkload = new WaveWorkload(numWireTasks, SCALE_WIRE_COUNT);
        int[] rates = {0, 1, 100, 500};
        int wireWarmupWaves = 2;
        int wireWaves = 7;

        for (int bps : rates) {
          long baseW = measureLiveHeapBytes();
          String[] lines =
              buildAgedWireLineDataset(
                  new WireDatasetOptions(SCALE_WIRE_COUNT, bps, DEFAULT_WIRE_DATASET_SEED));
          double wireLiveMb = Math.max(0L, measureLiveHeapBytes() - baseW) / BYTES_PER_MIB;

          for (int w = 0; w < wireWarmupWaves; w++) {
            runParallelWave(
                runner,
                wireWorkload,
                (tid, wid) -> {
                  int st = tid * PARALLEL_WIRE_TASK_SLICE;
                  int ln = Math.min(PARALLEL_WIRE_TASK_SLICE, SCALE_WIRE_COUNT - st);
                  WireFrameSlice slice = new WireFrameSlice(lines, st, ln);
                  ingestWireExceptionsSlice(slice, controllers);
                  ingestWireStacklessSlice(slice, controllers);
                  ingestWireSealedSlice(slice, controllers);
                  ingestWireBatchSlice(slice, controllers);
                });
          }
          System.gc();

          double[] fullMps = new double[wireWaves];
          double[] fullP99 = new double[wireWaves];
          double[] fullReq = new double[wireWaves];
          double[] noStMps = new double[wireWaves];
          double[] noStP99 = new double[wireWaves];
          double[] noStReq = new double[wireWaves];
          double[] sealMps = new double[wireWaves];
          double[] sealP99 = new double[wireWaves];
          double[] sealReq = new double[wireWaves];
          double[] batMps = new double[wireWaves];
          double[] batP99 = new double[wireWaves];
          double[] batReq = new double[wireWaves];
          WireIngestSummary sumExc = null;
          WireIngestSummary sumSeal = null;
          WireIngestSummary sumBat = null;

          for (int i = 0; i < wireWaves; i++) {
            WireIngestSummary[] p1 = new WireIngestSummary[numWireTasks];
            WaveMeasurement w1 =
                runParallelWave(
                    runner,
                    wireWorkload,
                    (tid, wid) -> {
                      int st = tid * PARALLEL_WIRE_TASK_SLICE;
                      int ln = Math.min(PARALLEL_WIRE_TASK_SLICE, SCALE_WIRE_COUNT - st);
                      p1[tid] =
                          ingestWireExceptionsSlice(new WireFrameSlice(lines, st, ln), controllers);
                    });
            fullMps[i] = w1.throughputMps();
            fullP99[i] = w1.p99TaskMs();
            fullReq[i] = w1.reqRamMb();
            if (i == 0) {
              sumExc = mergeWireSummaries(p1);
            }

            WaveMeasurement w2 =
                runParallelWave(
                    runner,
                    wireWorkload,
                    (tid, wid) -> {
                      int st = tid * PARALLEL_WIRE_TASK_SLICE;
                      int ln = Math.min(PARALLEL_WIRE_TASK_SLICE, SCALE_WIRE_COUNT - st);
                      ingestWireStacklessSlice(new WireFrameSlice(lines, st, ln), controllers);
                    });
            noStMps[i] = w2.throughputMps();
            noStP99[i] = w2.p99TaskMs();
            noStReq[i] = w2.reqRamMb();

            WireIngestSummary[] p3 = new WireIngestSummary[numWireTasks];
            WaveMeasurement w3 =
                runParallelWave(
                    runner,
                    wireWorkload,
                    (tid, wid) -> {
                      int st = tid * PARALLEL_WIRE_TASK_SLICE;
                      int ln = Math.min(PARALLEL_WIRE_TASK_SLICE, SCALE_WIRE_COUNT - st);
                      p3[tid] =
                          ingestWireSealedSlice(new WireFrameSlice(lines, st, ln), controllers);
                    });
            sealMps[i] = w3.throughputMps();
            sealP99[i] = w3.p99TaskMs();
            sealReq[i] = w3.reqRamMb();
            if (i == 0) {
              sumSeal = mergeWireSummaries(p3);
            }

            WireIngestSummary[] p4 = new WireIngestSummary[numWireTasks];
            WaveMeasurement w4 =
                runParallelWave(
                    runner,
                    wireWorkload,
                    (tid, wid) -> {
                      int st = tid * PARALLEL_WIRE_TASK_SLICE;
                      int ln = Math.min(PARALLEL_WIRE_TASK_SLICE, SCALE_WIRE_COUNT - st);
                      p4[tid] =
                          ingestWireBatchSlice(new WireFrameSlice(lines, st, ln), controllers);
                    });
            batMps[i] = w4.throughputMps();
            batP99[i] = w4.p99TaskMs();
            batReq[i] = w4.reqRamMb();
            if (i == 0) {
              sumBat = mergeWireSummaries(p4);
            }
          }

          boolean parityW = sumExc.equals(sumSeal) && sumSeal.equals(sumBat);
          System.out.printf(
              "  Reject Rate %5.2f%% (%,7d rejected / %,d | LiveRAM %.0f MB | parity=%s):%n"
                  + "    Full-Stack Exception : %6.1f M frames/s | task p99 %5.2f ms | ReqRAM"
                  + " %5.1f MB/wave%n"
                  + "    Stackless Exception  : %6.1f M frames/s | task p99 %5.2f ms | ReqRAM"
                  + " %5.1f MB/wave%n"
                  + "    Sealed Switch Outcome: %6.1f M frames/s | task p99 %5.2f ms | ReqRAM"
                  + " %5.1f MB/wave%n"
                  + "    1024-Batch Collector : %6.1f M frames/s | task p99 %5.2f ms | ReqRAM"
                  + " %5.1f MB/wave%n",
              bps / BPS_TO_PERCENT_DIVISOR,
              sumExc.rejectedLines(),
              SCALE_WIRE_COUNT,
              wireLiveMb,
              parityW ? "PASS" : "FAIL",
              median(fullMps),
              median(fullP99),
              median(fullReq),
              median(noStMps),
              median(noStP99),
              median(noStReq),
              median(sealMps),
              median(sealP99),
              median(sealReq),
              median(batMps),
              median(batP99),
              median(batReq));
        }
      }
    } finally {
      pool.shutdownNow();
    }
  }
}
