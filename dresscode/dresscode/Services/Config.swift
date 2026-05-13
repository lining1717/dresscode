import Foundation
import Supabase

/// 读取 Config.plist 中的 Supabase 配置，提供全局 SupabaseClient 单例
enum Config {
    static let supabaseURL: URL = {
        guard let path = Bundle.main.path(forResource: "Config", ofType: "plist"),
              let dict = NSDictionary(contentsOfFile: path),
              let urlString = dict["SUPABASE_URL"] as? String,
              let url = URL(string: urlString) else {
            fatalError("❌ Config.plist 中缺少 SUPABASE_URL")
        }
        return url
    }()

    static let supabaseKey: String = {
        guard let path = Bundle.main.path(forResource: "Config", ofType: "plist"),
              let dict = NSDictionary(contentsOfFile: path),
              let key = dict["SUPABASE_KEY"] as? String else {
            fatalError("❌ Config.plist 中缺少 SUPABASE_KEY")
        }
        return key
    }()
}

/// 全局 Supabase 客户端
let supabase = SupabaseClient(
    supabaseURL: Config.supabaseURL,
    supabaseKey: Config.supabaseKey
)
