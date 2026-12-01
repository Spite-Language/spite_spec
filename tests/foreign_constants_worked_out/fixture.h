#define FIXTURE_MASK 0x10
#define FIXTURE_OCTAL 017
#define FIXTURE_LIMIT 2
#define FIXTURE_MAKE_VERSION(variant, major, minor, patch) \
    ((((uint32_t)(variant)) << 29U) | (((uint32_t)(major)) << 22U) | (((uint32_t)(minor)) << 12U) | ((uint32_t)(patch)))
#define FIXTURE_VERSION_1_3 FIXTURE_MAKE_VERSION(0, 1, 3, 0)// the version a program asks for
#define FIXTURE_ALL_BITS (~0U)
#define FIXTURE_WHOLE_SIZE (~0ULL)
#define FIXTURE_NEGATIVE (-5)
/* a comment that spans
   two lines */
typedef unsigned int FixtureFlags;
#define FIXTURE_TRIPLED ((FixtureFlags)FIXTURE_LIMIT * 3)
typedef enum FixtureFormat {
    FIXTURE_FORMAT_UNDEFINED = 0,
    FIXTURE_FORMAT_R8G8B8A8_UNORM = 37,
    FIXTURE_FORMAT_NEXT,
    FIXTURE_FORMAT_ALIAS = FIXTURE_FORMAT_R8G8B8A8_UNORM,
    FIXTURE_FORMAT_MAX_ENUM = 0x7FFFFFFF
} FixtureFormat;
enum { FIXTURE_FIRST, FIXTURE_SECOND, FIXTURE_SHIFTED = 1 << 4 };
