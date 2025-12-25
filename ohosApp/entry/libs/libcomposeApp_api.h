#ifndef KONAN_LIBCOMPOSEAPP_H
#define KONAN_LIBCOMPOSEAPP_H
#ifdef __cplusplus
extern "C" {
#endif
#ifdef __cplusplus
typedef bool            libcomposeApp_KBoolean;
#else
typedef _Bool           libcomposeApp_KBoolean;
#endif
typedef unsigned short     libcomposeApp_KChar;
typedef signed char        libcomposeApp_KByte;
typedef short              libcomposeApp_KShort;
typedef int                libcomposeApp_KInt;
typedef long long          libcomposeApp_KLong;
typedef unsigned char      libcomposeApp_KUByte;
typedef unsigned short     libcomposeApp_KUShort;
typedef unsigned int       libcomposeApp_KUInt;
typedef unsigned long long libcomposeApp_KULong;
typedef float              libcomposeApp_KFloat;
typedef double             libcomposeApp_KDouble;
typedef float __attribute__ ((__vector_size__ (16))) libcomposeApp_KVector128;
typedef void*              libcomposeApp_KNativePtr;
struct libcomposeApp_KType;
typedef struct libcomposeApp_KType libcomposeApp_KType;

typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_Byte;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_Short;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_Int;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_Long;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_Float;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_Double;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_Char;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_Boolean;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_Unit;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_UByte;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_UShort;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_UInt;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_kotlin_ULong;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_com_ending0421_kmpohosmvp_Platform;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_com_ending0421_kmpohosmvp_AppViewModel;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_com_ending0421_kmpohosmvp_Greeting;
typedef struct {
  libcomposeApp_KNativePtr pinned;
} libcomposeApp_kref_com_ending0421_kmpohosmvp_OhosPlatform;

extern void* KMP_GetGreeting();
extern void* KMP_GetPlatformName();
extern libcomposeApp_KBoolean KMP_Initialize();

typedef struct {
  /* Service functions. */
  void (*DisposeStablePointer)(libcomposeApp_KNativePtr ptr);
  void (*DisposeString)(const char* string);
  libcomposeApp_KBoolean (*IsInstance)(libcomposeApp_KNativePtr ref, const libcomposeApp_KType* type);
  libcomposeApp_kref_kotlin_Byte (*createNullableByte)(libcomposeApp_KByte);
  libcomposeApp_KByte (*getNonNullValueOfByte)(libcomposeApp_kref_kotlin_Byte);
  libcomposeApp_kref_kotlin_Short (*createNullableShort)(libcomposeApp_KShort);
  libcomposeApp_KShort (*getNonNullValueOfShort)(libcomposeApp_kref_kotlin_Short);
  libcomposeApp_kref_kotlin_Int (*createNullableInt)(libcomposeApp_KInt);
  libcomposeApp_KInt (*getNonNullValueOfInt)(libcomposeApp_kref_kotlin_Int);
  libcomposeApp_kref_kotlin_Long (*createNullableLong)(libcomposeApp_KLong);
  libcomposeApp_KLong (*getNonNullValueOfLong)(libcomposeApp_kref_kotlin_Long);
  libcomposeApp_kref_kotlin_Float (*createNullableFloat)(libcomposeApp_KFloat);
  libcomposeApp_KFloat (*getNonNullValueOfFloat)(libcomposeApp_kref_kotlin_Float);
  libcomposeApp_kref_kotlin_Double (*createNullableDouble)(libcomposeApp_KDouble);
  libcomposeApp_KDouble (*getNonNullValueOfDouble)(libcomposeApp_kref_kotlin_Double);
  libcomposeApp_kref_kotlin_Char (*createNullableChar)(libcomposeApp_KChar);
  libcomposeApp_KChar (*getNonNullValueOfChar)(libcomposeApp_kref_kotlin_Char);
  libcomposeApp_kref_kotlin_Boolean (*createNullableBoolean)(libcomposeApp_KBoolean);
  libcomposeApp_KBoolean (*getNonNullValueOfBoolean)(libcomposeApp_kref_kotlin_Boolean);
  libcomposeApp_kref_kotlin_Unit (*createNullableUnit)(void);
  libcomposeApp_kref_kotlin_UByte (*createNullableUByte)(libcomposeApp_KUByte);
  libcomposeApp_KUByte (*getNonNullValueOfUByte)(libcomposeApp_kref_kotlin_UByte);
  libcomposeApp_kref_kotlin_UShort (*createNullableUShort)(libcomposeApp_KUShort);
  libcomposeApp_KUShort (*getNonNullValueOfUShort)(libcomposeApp_kref_kotlin_UShort);
  libcomposeApp_kref_kotlin_UInt (*createNullableUInt)(libcomposeApp_KUInt);
  libcomposeApp_KUInt (*getNonNullValueOfUInt)(libcomposeApp_kref_kotlin_UInt);
  libcomposeApp_kref_kotlin_ULong (*createNullableULong)(libcomposeApp_KULong);
  libcomposeApp_KULong (*getNonNullValueOfULong)(libcomposeApp_kref_kotlin_ULong);

  /* User functions. */
  struct {
    struct {
      struct {
        struct {
          struct {
            struct {
              libcomposeApp_KType* (*_type)(void);
              libcomposeApp_kref_com_ending0421_kmpohosmvp_AppViewModel (*AppViewModel)();
              const char* (*getAppName)(libcomposeApp_kref_com_ending0421_kmpohosmvp_AppViewModel thiz);
              const char* (*getGreeting)(libcomposeApp_kref_com_ending0421_kmpohosmvp_AppViewModel thiz);
              const char* (*getPlatformInfo)(libcomposeApp_kref_com_ending0421_kmpohosmvp_AppViewModel thiz);
              const char* (*getVersion)(libcomposeApp_kref_com_ending0421_kmpohosmvp_AppViewModel thiz);
            } AppViewModel;
            struct {
              libcomposeApp_KType* (*_type)(void);
              libcomposeApp_kref_com_ending0421_kmpohosmvp_Greeting (*Greeting)();
              const char* (*greet)(libcomposeApp_kref_com_ending0421_kmpohosmvp_Greeting thiz);
            } Greeting;
            struct {
              libcomposeApp_KType* (*_type)(void);
              const char* (*get_name)(libcomposeApp_kref_com_ending0421_kmpohosmvp_Platform thiz);
            } Platform;
            struct {
              libcomposeApp_KType* (*_type)(void);
              libcomposeApp_kref_com_ending0421_kmpohosmvp_OhosPlatform (*OhosPlatform)();
              const char* (*get_name)(libcomposeApp_kref_com_ending0421_kmpohosmvp_OhosPlatform thiz);
            } OhosPlatform;
            void* (*getGreeting)();
            void* (*getPlatformName)();
            libcomposeApp_KBoolean (*initialize)();
            libcomposeApp_kref_com_ending0421_kmpohosmvp_Platform (*getPlatform)();
          } kmpohosmvp;
        } ending0421;
      } com;
    } root;
  } kotlin;
} libcomposeApp_ExportedSymbols;
extern libcomposeApp_ExportedSymbols* libcomposeApp_symbols(void);
#ifdef __cplusplus
}  /* extern "C" */
#endif
#endif  /* KONAN_LIBCOMPOSEAPP_H */
