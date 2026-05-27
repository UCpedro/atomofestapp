import Foundation

// ============================================================================
// CONFIGURACIÓN DE SUPABASE — Átomo Fest
// ============================================================================
//
// PASOS PARA CONECTAR TU PROYECTO:
//
// 1. Entra a https://app.supabase.com y abre tu proyecto.
// 2. Ve a Project Settings → API.
// 3. Copia:
//      - "Project URL"  → pégalo abajo en supabaseURL
//      - "anon public"  → pégalo abajo en supabaseAnonKey
//
// NUNCA pegues aquí la "service_role" key. Solo se usa la anon key en el cliente.
//
// Una vez pegadas las credenciales, ejecuta el archivo supabase_schema.sql
// en el SQL Editor de Supabase para crear todas las tablas, políticas y
// funciones que la app necesita. Luego crea los buckets de Storage:
//   - feed-photos  (public)
//   - snapshots    (public)
//   - avatars      (public)
//
// ============================================================================

enum SupabaseConfig {
    /// Project URL de tu proyecto Supabase.
    /// Ejemplo: URL(string: "https://xxxxxxxxxxxxx.supabase.co")!
    static let supabaseURL = URL(string: "https://gpsgtihlvmlhztdpvaqy.supabase.co")!

    /// Llave pública (publishable / anon). NUNCA uses la service_role aquí.
    static let supabaseAnonKey = "sb_publishable_rYLjRbX0xlEgrk3GOje8HA_xklnt8wM"

    /// True si todavía no se pegaron credenciales reales — la app entra en
    /// modo "preview" sin conectarse a Supabase y muestra datos vacíos.
    static var isConfigured: Bool {
        supabaseAnonKey != "TU_SUPABASE_ANON_KEY"
            && !supabaseAnonKey.isEmpty
            && supabaseURL.absoluteString != "TU_SUPABASE_URL"
    }
}
