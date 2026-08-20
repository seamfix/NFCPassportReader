#define OPJ_PACKAGE_VERSION "2.5.4"

/* Apple platforms provide both; there is no malloc.h and no guaranteed aligned_alloc. */
#define OPJ_HAVE_FSEEKO 1
#define OPJ_HAVE_POSIX_MEMALIGN 1

#if !defined(_POSIX_C_SOURCE)
#define _POSIX_C_SOURCE 200112L
#endif

/* Endianness comes from the compiler on Apple platforms. */
