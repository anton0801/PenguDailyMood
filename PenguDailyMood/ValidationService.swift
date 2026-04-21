import Supabase
import Foundation

protocol ValidationService {
    func validate() async throws -> Bool
}

final class SupabaseValidationService: ValidationService {
    private let client: SupabaseClient
    
    init() {
        self.client = SupabaseClient(
            supabaseURL: URL(string: "https://xmmxsxlvicnuihqnrbgm.supabase.co")!,
            supabaseKey: "sb_publishable_dAXc3LuGGqiTYRCAbVLVnQ_UwqYYmwu"
        )
    }
    
    func validate() async throws -> Bool {
        do {
            let response: [ValidationRow] = try await client
                .from("validation")
                .select()
                .limit(1)
                .execute()
                .value
            
            guard let firstRow = response.first else {
                return false
            }
            
            return firstRow.isValid
        } catch {
            print("🐧 [PenguDaily] Validation error: \(error)")
            throw error
        }
    }
}
