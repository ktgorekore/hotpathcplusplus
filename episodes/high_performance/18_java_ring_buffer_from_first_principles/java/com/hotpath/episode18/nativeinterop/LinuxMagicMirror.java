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

package com.hotpath.episode18.nativeinterop;

import com.hotpath.episode18.model.TelemetryFrameLayout;
import com.hotpath.episode18.ring.V5OffHeapSegmentRing.ArenaMode;
import java.lang.foreign.Arena;
import java.lang.foreign.FunctionDescriptor;
import java.lang.foreign.Linker;
import java.lang.foreign.MemorySegment;
import java.lang.foreign.SymbolLookup;
import java.lang.foreign.ValueLayout;
import java.lang.invoke.MethodHandle;

/**
 * Pure Java 25 Virtual Memory "Magic Mirror" allocator using the finalized FFM API (JEP 454).
 *
 * <p>Direct pure-Java counterpart to Episode 03's C++20 {@code BroadcastRingBuffer::Create}: maps a
 * single physical RAM block (backed by Linux {@code memfd_create} or POSIX {@code shm_open}) TWICE
 * back-to-back into a {@code 2 * capacity} contiguous virtual address window.
 *
 * <p>ZERO JNI. ZERO C wrapper library. ZERO {@code sun.misc.Unsafe} (JEP 498 compliant).
 *
 * <p>Virtual Address Layout ({@code 2 * capacity}):
 *
 * <pre>
 *   [base .. base + capacity)          ---> Physical Pages [0 .. capacity)
 *   [base + capacity .. base + 2*cap)  ---> Same Physical Pages [0 .. capacity)
 * </pre>
 *
 * <p>Any variable-length telemetry frame straddling the end of the ring reads and writes as ONE
 * contiguous, branchless, zero-copy slice!
 *
 * <p>Trade-offs:
 *
 * <ul>
 *   <li>Linux/POSIX-specific syscalls; requires {@code --enable-native-access} for restricted FFM
 *       downcalls &amp; {@code MemorySegment.reinterpret}.
 *   <li>Capacity must be a multiple of OS {@code PAGE_SIZE} (4 KiB) and power-of-two for bitmask
 *       indexing; reserves {@code 2x} virtual address space (still only {@code 1x} physical RAM).
 * </ul>
 */
public final class LinuxMagicMirror implements AutoCloseable {

  // Linux x86-64 / AArch64 POSIX constants (verified against <sys/mman.h> & <fcntl.h>)
  private static final int PROT_NONE = 0x0;
  private static final int PROT_READ = 0x1;
  private static final int PROT_WRITE = 0x2;
  private static final int MAP_SHARED = 0x01;
  private static final int MAP_PRIVATE = 0x02;
  private static final int MAP_FIXED = 0x10;
  private static final int MAP_ANONYMOUS = 0x20;
  private static final int MFD_CLOEXEC = 0x0001;
  private static final int O_RDWR = 0x02;
  private static final int O_CREAT = 0x40;
  private static final int SHM_MODE_0600 = 0x180;
  private static final int SC_PAGESIZE = 30;
  private static final long MAP_FAILED_ADDR = -1L;

  private static final long DEFAULT_PAGE_SIZE_BYTES = 4096L;
  private static final long CACHE_LINE_ALIGNMENT_BYTES = 64L;
  private static final long DOUBLE_MIRROR_MULTIPLIER = 2L;
  private static final int ANONYMOUS_FD = -1;
  private static final long ZERO_FILE_OFFSET = 0L;
  private static final String MEMFD_NAME = "hotpath_ep18_ring";
  private static final String META_SUFFIX = "_meta";
  private static final String DATA_SUFFIX = "_data";

  private static final Linker LINKER = Linker.nativeLinker();
  private static final SymbolLookup LIBC = LINKER.defaultLookup();

  private static final MethodHandle MEMFD_CREATE =
      downcall(
          "memfd_create",
          FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.JAVA_INT));
  private static final MethodHandle SHM_OPEN =
      downcall(
          "shm_open",
          FunctionDescriptor.of(
              ValueLayout.JAVA_INT,
              ValueLayout.ADDRESS,
              ValueLayout.JAVA_INT,
              ValueLayout.JAVA_INT));
  private static final MethodHandle SHM_UNLINK =
      downcall("shm_unlink", FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS));
  private static final MethodHandle FTRUNCATE =
      downcall(
          "ftruncate",
          FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.JAVA_INT, ValueLayout.JAVA_LONG));
  private static final MethodHandle MMAP =
      downcall(
          "mmap",
          FunctionDescriptor.of(
              ValueLayout.ADDRESS,
              ValueLayout.ADDRESS,
              ValueLayout.JAVA_LONG,
              ValueLayout.JAVA_INT,
              ValueLayout.JAVA_INT,
              ValueLayout.JAVA_INT,
              ValueLayout.JAVA_LONG));
  private static final MethodHandle MUNMAP =
      downcall(
          "munmap",
          FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.ADDRESS, ValueLayout.JAVA_LONG));
  private static final MethodHandle CLOSE =
      downcall("close", FunctionDescriptor.of(ValueLayout.JAVA_INT, ValueLayout.JAVA_INT));
  private static final MethodHandle SYSCONF =
      downcall("sysconf", FunctionDescriptor.of(ValueLayout.JAVA_LONG, ValueLayout.JAVA_INT));

  @SuppressWarnings("restricted")
  private static MethodHandle downcall(String symbol, FunctionDescriptor desc) {
    MemorySegment addr =
        LIBC.find(symbol)
            .orElseThrow(() -> new UnsatisfiedLinkError("Missing libc symbol: " + symbol));
    return LINKER.downcallHandle(addr, desc);
  }

  private record MirrorMapping(
      Arena arena,
      ArenaMode arenaMode,
      MemorySegment headerSegment,
      MemorySegment mirroredDataSegment,
      long dataCapacity,
      String shmBaseName,
      boolean ownerUnlinksShm) {}

  private final Arena arena;
  private final ArenaMode arenaMode;
  private final MemorySegment headerSegment;
  private final MemorySegment mirroredDataSegment;
  private final long dataCapacity;
  private final String shmBaseName;
  private final boolean ownerUnlinksShm;

  private LinuxMagicMirror(MirrorMapping mapping) {
    this.arena = mapping.arena();
    this.arenaMode = mapping.arenaMode();
    this.headerSegment = mapping.headerSegment();
    this.mirroredDataSegment = mapping.mirroredDataSegment();
    this.dataCapacity = mapping.dataCapacity();
    this.shmBaseName = mapping.shmBaseName();
    this.ownerUnlinksShm = mapping.ownerUnlinksShm();
  }

  /** Queries the host OS virtual memory page size via {@code sysconf(_SC_PAGESIZE)}. */
  public static long osPageSize() {
    try {
      long ps = (long) SYSCONF.invokeExact(SC_PAGESIZE);
      return (ps >= DEFAULT_PAGE_SIZE_BYTES && (ps & (ps - 1L)) == 0L)
          ? ps
          : DEFAULT_PAGE_SIZE_BYTES;
    } catch (Throwable t) {
      return DEFAULT_PAGE_SIZE_BYTES;
    }
  }

  /**
   * Creates an anonymous in-process Magic-Mirror ring backed by Linux {@code memfd_create}.
   *
   * @param dataCapacity power-of-two capacity in bytes, multiple of OS page size (e.g., 4 MiB).
   * @param mode FFM {@link ArenaMode} controlling lifecycle &amp; C2 scoped-access checks.
   */
  public static LinuxMagicMirror createAnonymous(long dataCapacity, ArenaMode mode) {
    validateCapacity(dataCapacity);
    Arena arena = createArena(mode);
    int fd = ANONYMOUS_FD;
    try {
      try (Arena tmp = Arena.ofConfined()) {
        MemorySegment name = tmp.allocateFrom(MEMFD_NAME);
        fd = (int) MEMFD_CREATE.invokeExact(name, MFD_CLOEXEC);
      }
      if (fd < 0) {
        throw new IllegalStateException("memfd_create failed: fd=" + fd);
      }
      int rc = (int) FTRUNCATE.invokeExact(fd, dataCapacity);
      if (rc != 0) {
        throw new IllegalStateException("ftruncate failed: rc=" + rc);
      }
      MemorySegment mirrored = mapDoubleMirror(fd, dataCapacity, arena);
      MemorySegment header =
          arena.allocate(TelemetryFrameLayout.HEADER_SIZE_BYTES, CACHE_LINE_ALIGNMENT_BYTES);
      header.fill((byte) 0);
      // Pre-fault physical data pages so demand paging never distorts benchmark timing.
      mirrored.asSlice(ZERO_FILE_OFFSET, dataCapacity).fill((byte) 0);
      return new LinuxMagicMirror(
          new MirrorMapping(arena, mode, header, mirrored, dataCapacity, null, false));
    } catch (Throwable t) {
      if (mode == ArenaMode.SHARED) {
        arena.close();
      }
      throw new RuntimeException("Failed to create anonymous LinuxMagicMirror", t);
    } finally {
      safeCloseFd(fd);
    }
  }

  /**
   * Creates a named cross-process POSIX shared-memory Magic-Mirror ring ({@code <name>_meta} +
   * {@code <name>_data}) that C++20 or other JVM processes can attach to zero-copy.
   */
  public static LinuxMagicMirror createSharedIpc(
      String shmBaseName, long dataCapacity, ArenaMode mode) {
    validateCapacity(dataCapacity);
    if (!shmBaseName.startsWith("/")) {
      throw new IllegalArgumentException("POSIX shm name must start with '/': " + shmBaseName);
    }
    Arena arena = createArena(mode);
    String metaName = shmBaseName + META_SUFFIX;
    String dataName = shmBaseName + DATA_SUFFIX;
    int metaFd = ANONYMOUS_FD;
    int dataFd = ANONYMOUS_FD;
    try {
      unlinkQuietly(metaName);
      unlinkQuietly(dataName);
      try (Arena tmp = Arena.ofConfined()) {
        metaFd =
            (int) SHM_OPEN.invokeExact(tmp.allocateFrom(metaName), O_CREAT | O_RDWR, SHM_MODE_0600);
        dataFd =
            (int) SHM_OPEN.invokeExact(tmp.allocateFrom(dataName), O_CREAT | O_RDWR, SHM_MODE_0600);
      }
      if (metaFd < 0 || dataFd < 0) {
        throw new IllegalStateException("shm_open failed: metaFd=" + metaFd + ", dataFd=" + dataFd);
      }
      if ((int) FTRUNCATE.invokeExact(metaFd, TelemetryFrameLayout.HEADER_SIZE_BYTES) != 0) {
        throw new IllegalStateException("ftruncate meta failed");
      }
      if ((int) FTRUNCATE.invokeExact(dataFd, dataCapacity) != 0) {
        throw new IllegalStateException("ftruncate data failed");
      }

      MemorySegment header = mapSingleShared(metaFd, TelemetryFrameLayout.HEADER_SIZE_BYTES, arena);
      MemorySegment mirrored = mapDoubleMirror(dataFd, dataCapacity, arena);
      header.fill((byte) 0);
      mirrored.asSlice(ZERO_FILE_OFFSET, dataCapacity).fill((byte) 0);
      return new LinuxMagicMirror(
          new MirrorMapping(arena, mode, header, mirrored, dataCapacity, shmBaseName, true));
    } catch (Throwable t) {
      if (mode == ArenaMode.SHARED) {
        arena.close();
      }
      unlinkQuietly(metaName);
      unlinkQuietly(dataName);
      throw new RuntimeException("Failed to create POSIX shared IPC MagicMirror", t);
    } finally {
      safeCloseFd(metaFd);
      safeCloseFd(dataFd);
    }
  }

  /** Attaches to an existing POSIX shared-memory Magic-Mirror ring created by Java or C++20. */
  public static LinuxMagicMirror attachSharedIpc(String shmBaseName, ArenaMode mode) {
    Arena arena = createArena(mode);
    String metaName = shmBaseName + META_SUFFIX;
    String dataName = shmBaseName + DATA_SUFFIX;
    int metaFd = ANONYMOUS_FD;
    int dataFd = ANONYMOUS_FD;
    try {
      try (Arena tmp = Arena.ofConfined()) {
        metaFd = (int) SHM_OPEN.invokeExact(tmp.allocateFrom(metaName), O_RDWR, 0);
        dataFd = (int) SHM_OPEN.invokeExact(tmp.allocateFrom(dataName), O_RDWR, 0);
      }
      if (metaFd < 0 || dataFd < 0) {
        throw new IllegalStateException(
            "shm_open attach failed for "
                + shmBaseName
                + " (metaFd="
                + metaFd
                + ", dataFd="
                + dataFd
                + ")");
      }
      MemorySegment header = mapSingleShared(metaFd, TelemetryFrameLayout.HEADER_SIZE_BYTES, arena);
      // Pair with producer's VH_LONG.setRelease(header, HDR_MAGIC, RING_MAGIC) for JMM acquire!
      long magic =
          (long) TelemetryFrameLayout.VH_LONG.getAcquire(header, TelemetryFrameLayout.HDR_MAGIC);
      if (magic != TelemetryFrameLayout.RING_MAGIC) {
        throw new IllegalStateException("Invalid shared ring magic: 0x" + Long.toHexString(magic));
      }
      long capacity =
          header.get(TelemetryFrameLayout.LONG_LE, TelemetryFrameLayout.HDR_DATA_CAPACITY);
      validateCapacity(capacity);
      MemorySegment mirrored = mapDoubleMirror(dataFd, capacity, arena);
      return new LinuxMagicMirror(
          new MirrorMapping(arena, mode, header, mirrored, capacity, shmBaseName, false));
    } catch (Throwable t) {
      if (mode == ArenaMode.SHARED) {
        arena.close();
      }
      throw new RuntimeException("Failed to attach to POSIX shared IPC MagicMirror", t);
    } finally {
      safeCloseFd(metaFd);
      safeCloseFd(dataFd);
    }
  }

  /**
   * Performs the 3-step POSIX MMU double-mapping:
   *
   * <ol>
   *   <li>Reserve {@code 2 * capacity} contiguous virtual pages ({@code PROT_NONE}).
   *   <li>Map {@code fd[0 .. capacity)} at {@code base} ({@code MAP_SHARED | MAP_FIXED}).
   *   <li>Map {@code fd[0 .. capacity)} AGAIN at {@code base + capacity}.
   * </ol>
   */
  @SuppressWarnings("restricted")
  private static MemorySegment mapDoubleMirror(int fd, long capacity, Arena arena)
      throws Throwable {
    long totalVirtualBytes = DOUBLE_MIRROR_MULTIPLIER * capacity;
    MemorySegment base =
        (MemorySegment)
            MMAP.invokeExact(
                MemorySegment.NULL,
                totalVirtualBytes,
                PROT_NONE,
                MAP_PRIVATE | MAP_ANONYMOUS,
                ANONYMOUS_FD,
                ZERO_FILE_OFFSET);
    if (base.address() == MAP_FAILED_ADDR) {
      throw new IllegalStateException("mmap(PROT_NONE, 2*capacity) failed");
    }

    MemorySegment firstHalf =
        (MemorySegment)
            MMAP.invokeExact(
                base,
                capacity,
                PROT_READ | PROT_WRITE,
                MAP_SHARED | MAP_FIXED,
                fd,
                ZERO_FILE_OFFSET);
    if (firstHalf.address() == MAP_FAILED_ADDR) {
      int ignored = (int) MUNMAP.invokeExact(base, totalVirtualBytes);
      throw new IllegalStateException("mmap(firstHalf) failed (munmap=" + ignored + ")");
    }

    MemorySegment secondAddr = MemorySegment.ofAddress(base.address() + capacity);
    MemorySegment secondHalf =
        (MemorySegment)
            MMAP.invokeExact(
                secondAddr,
                capacity,
                PROT_READ | PROT_WRITE,
                MAP_SHARED | MAP_FIXED,
                fd,
                ZERO_FILE_OFFSET);
    if (secondHalf.address() == MAP_FAILED_ADDR) {
      int ignored = (int) MUNMAP.invokeExact(base, totalVirtualBytes);
      throw new IllegalStateException("mmap(secondHalf) failed (munmap=" + ignored + ")");
    }

    // Bind raw OS virtual address to Java 25 Arena lifetime with automatic munmap cleanup!
    return base.reinterpret(
        totalVirtualBytes,
        arena,
        seg -> {
          try {
            int ignored = (int) MUNMAP.invokeExact(seg, totalVirtualBytes);
          } catch (Throwable ignored) {
            // Cleanup hooks must not throw during Arena teardown.
          }
        });
  }

  @SuppressWarnings("restricted")
  private static MemorySegment mapSingleShared(int fd, long bytes, Arena arena) throws Throwable {
    MemorySegment base =
        (MemorySegment)
            MMAP.invokeExact(
                MemorySegment.NULL,
                bytes,
                PROT_READ | PROT_WRITE,
                MAP_SHARED,
                fd,
                ZERO_FILE_OFFSET);
    if (base.address() == MAP_FAILED_ADDR) {
      throw new IllegalStateException("mmap(header) failed");
    }
    return base.reinterpret(
        bytes,
        arena,
        seg -> {
          try {
            int ignored = (int) MUNMAP.invokeExact(seg, bytes);
          } catch (Throwable ignored) {
            // Best-effort munmap cleanup.
          }
        });
  }

  private static Arena createArena(ArenaMode mode) {
    return switch (mode) {
      case SHARED -> Arena.ofShared();
      case AUTO -> Arena.ofAuto();
      case GLOBAL -> Arena.global();
    };
  }

  private static void validateCapacity(long capacity) {
    long ps = osPageSize();
    if (capacity <= 0 || (capacity & (capacity - 1L)) != 0L || (capacity % ps) != 0L) {
      throw new IllegalArgumentException(
          "MagicMirror capacity must be power-of-two and multiple of page size "
              + ps
              + ", got "
              + capacity);
    }
  }

  private static void safeCloseFd(int fd) {
    if (fd >= 0) {
      try {
        int ignored = (int) CLOSE.invokeExact(fd);
      } catch (Throwable ignored) {
        // Ignore close errors in cleanup path.
      }
    }
  }

  /** Unlinks a POSIX shared-memory object name quietly (best-effort cleanup). */
  public static void unlinkQuietly(String shmName) {
    try (Arena tmp = Arena.ofConfined()) {
      int ignored = (int) SHM_UNLINK.invokeExact(tmp.allocateFrom(shmName));
    } catch (Throwable ignored) {
      // Non-fatal if already unlinked.
    }
  }

  public MemorySegment headerSegment() {
    return headerSegment;
  }

  public MemorySegment mirroredDataSegment() {
    return mirroredDataSegment;
  }

  public long dataCapacity() {
    return dataCapacity;
  }

  public ArenaMode arenaMode() {
    return arenaMode;
  }

  @Override
  public void close() {
    if (arenaMode == ArenaMode.SHARED) {
      arena.close();
    }
    if (ownerUnlinksShm && shmBaseName != null) {
      unlinkQuietly(shmBaseName + META_SUFFIX);
      unlinkQuietly(shmBaseName + DATA_SUFFIX);
    }
  }
}
