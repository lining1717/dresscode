import SwiftUI

/// 根据颜色名称返回对应的 Color
func clothingColor(_ primaryColor: String) -> Color {
    let colorMap: [String: Color] = [
        "白色": .white, "黑色": .black, "灰色": .gray,
        "蓝色": .blue, "红色": .red, "米色": Color(red: 0.96, green: 0.93, blue: 0.86),
        "卡其色": Color(red: 0.76, green: 0.70, blue: 0.50),
    ]
    return colorMap[primaryColor] ?? .gray.opacity(0.3)
}
