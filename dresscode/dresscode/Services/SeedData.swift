import Foundation

/// 精选服装案例数据集 — 覆盖7大品类、4季、5场景、7种风格
enum SeedData {

    /// 生成案例衣物列表（不含 userId，导入时动态赋值）
    static func seedItems(for userId: String) -> [ClothingItem] {
        [
            // MARK: - 上衣 (12件)
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_white_shirt.png",
                category: .top, subCategory: "白衬衫",
                colors: ["白色"], primaryColor: "白色",
                material: "棉", styleTags: ["简约", "商务"],
                seasons: [.spring, .summer, .autumn],
                occasions: [.commute, .meeting, .clientVisit],
                brand: "UNIQLO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_blue_stripe_shirt.png",
                category: .top, subCategory: "蓝条纹衬衫",
                colors: ["蓝色", "白色"], primaryColor: "蓝色",
                material: "棉", styleTags: ["商务", "休闲"],
                seasons: [.spring, .summer],
                occasions: [.commute, .meeting],
                brand: "MUJI"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_white_tee.png",
                category: .top, subCategory: "白T恤",
                colors: ["白色"], primaryColor: "白色",
                material: "棉", styleTags: ["简约", "休闲"],
                seasons: [.spring, .summer, .autumn],
                occasions: [.casual, .sport, .commute],
                brand: "UNIQLO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_black_tee.png",
                category: .top, subCategory: "黑T恤",
                colors: ["黑色"], primaryColor: "黑色",
                material: "棉", styleTags: ["简约", "休闲", "街头"],
                seasons: [.spring, .summer, .autumn],
                occasions: [.casual, .commute],
                brand: "UNIQLO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_grey_tee.png",
                category: .top, subCategory: "灰T恤",
                colors: ["灰色"], primaryColor: "灰色",
                material: "棉", styleTags: ["简约", "休闲"],
                seasons: [.summer],
                occasions: [.casual, .sport],
                brand: "UNIQLO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_blue_stripe_tee.png",
                category: .top, subCategory: "条纹T恤",
                colors: ["蓝色", "白色"], primaryColor: "蓝色",
                material: "棉", styleTags: ["休闲", "复古"],
                seasons: [.spring, .summer],
                occasions: [.casual, .date],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_black_turtleneck.png",
                category: .top, subCategory: "黑色高领针织衫",
                colors: ["黑色"], primaryColor: "黑色",
                material: "羊毛", styleTags: ["优雅", "商务"],
                seasons: [.autumn, .winter],
                occasions: [.meeting, .date, .commute],
                brand: "COS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_beige_knit.png",
                category: .top, subCategory: "米色针织衫",
                colors: ["米色"], primaryColor: "米色",
                material: "羊毛", styleTags: ["优雅", "甜美"],
                seasons: [.autumn, .winter],
                occasions: [.date, .casual, .commute],
                brand: "COS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_grey_hoodie.png",
                category: .top, subCategory: "灰色卫衣",
                colors: ["灰色"], primaryColor: "灰色",
                material: "棉", styleTags: ["休闲", "运动"],
                seasons: [.autumn, .winter],
                occasions: [.casual, .sport],
                brand: "NIKE"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_white_blouse.png",
                category: .top, subCategory: "白色雪纺衫",
                colors: ["白色"], primaryColor: "白色",
                material: "丝", styleTags: ["优雅", "甜美"],
                seasons: [.spring, .summer],
                occasions: [.date, .meeting, .commute],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_black_polo.png",
                category: .top, subCategory: "黑色Polo衫",
                colors: ["黑色"], primaryColor: "黑色",
                material: "棉", styleTags: ["商务", "休闲"],
                seasons: [.spring, .summer, .autumn],
                occasions: [.commute, .meeting, .casual],
                brand: "LACOSTE"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/top_denim_shirt.png",
                category: .top, subCategory: "牛仔衬衫",
                colors: ["蓝色"], primaryColor: "蓝色",
                material: "牛仔", styleTags: ["休闲", "复古"],
                seasons: [.spring, .autumn],
                occasions: [.casual, .date],
                brand: "LEVI'S"
            ),

            // MARK: - 下装 (10件)
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_straight_jeans.png",
                category: .bottom, subCategory: "直筒牛仔裤",
                colors: ["蓝色"], primaryColor: "蓝色",
                material: "牛仔", styleTags: ["休闲", "简约"],
                seasons: [.spring, .autumn, .winter],
                occasions: [.casual, .commute],
                brand: "LEVI'S"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_black_trousers.png",
                category: .bottom, subCategory: "黑色西裤",
                colors: ["黑色"], primaryColor: "黑色",
                material: "化纤", styleTags: ["商务", "简约"],
                seasons: [.spring, .autumn, .winter],
                occasions: [.meeting, .clientVisit, .commute],
                brand: "UNIQLO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_khaki_chinos.png",
                category: .bottom, subCategory: "卡其裤",
                colors: ["卡其色"], primaryColor: "卡其色",
                material: "棉", styleTags: ["休闲", "商务"],
                seasons: [.spring, .autumn],
                occasions: [.commute, .casual],
                brand: "UNIQLO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_grey_trousers.png",
                category: .bottom, subCategory: "灰色西裤",
                colors: ["灰色"], primaryColor: "灰色",
                material: "羊毛", styleTags: ["商务", "优雅"],
                seasons: [.autumn, .winter],
                occasions: [.meeting, .clientVisit],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_black_wide.png",
                category: .bottom, subCategory: "黑色阔腿裤",
                colors: ["黑色"], primaryColor: "黑色",
                material: "化纤", styleTags: ["优雅", "简约"],
                seasons: [.spring, .summer, .autumn],
                occasions: [.commute, .date, .meeting],
                brand: "COS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_white_wide.png",
                category: .bottom, subCategory: "白色阔腿裤",
                colors: ["白色"], primaryColor: "白色",
                material: "棉", styleTags: ["优雅", "甜美"],
                seasons: [.spring, .summer],
                occasions: [.date, .casual, .commute],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_black_cargo.png",
                category: .bottom, subCategory: "黑色工装裤",
                colors: ["黑色"], primaryColor: "黑色",
                material: "棉", styleTags: ["街头", "运动"],
                seasons: [.spring, .autumn],
                occasions: [.casual, .sport],
                brand: "NIKE"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_denim_shorts.png",
                category: .bottom, subCategory: "牛仔短裤",
                colors: ["蓝色"], primaryColor: "蓝色",
                material: "牛仔", styleTags: ["休闲", "街头"],
                seasons: [.summer],
                occasions: [.casual, .date],
                brand: "LEVI'S"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_black_shorts.png",
                category: .bottom, subCategory: "黑色短裤",
                colors: ["黑色"], primaryColor: "黑色",
                material: "棉", styleTags: ["简约", "休闲"],
                seasons: [.summer],
                occasions: [.casual, .sport],
                brand: "UNIQLO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bottom_beige_casual.png",
                category: .bottom, subCategory: "米色休闲裤",
                colors: ["米色"], primaryColor: "米色",
                material: "棉", styleTags: ["休闲", "简约"],
                seasons: [.spring, .summer, .autumn],
                occasions: [.casual, .commute, .date],
                brand: "MUJI"
            ),

            // MARK: - 裙装 (8件)
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/dress_black_dress.png",
                category: .dress, subCategory: "黑色连衣裙",
                colors: ["黑色"], primaryColor: "黑色",
                material: "化纤", styleTags: ["优雅", "简约"],
                seasons: [.spring, .summer, .autumn],
                occasions: [.date, .meeting, .commute],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/dress_floral_dress.png",
                category: .dress, subCategory: "碎花连衣裙",
                colors: ["红色", "白色"], primaryColor: "红色",
                material: "丝", styleTags: ["甜美", "优雅"],
                seasons: [.spring, .summer],
                occasions: [.date, .casual],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/dress_white_shirtdress.png",
                category: .dress, subCategory: "白色衬衫裙",
                colors: ["白色"], primaryColor: "白色",
                material: "棉", styleTags: ["简约", "商务"],
                seasons: [.spring, .summer],
                occasions: [.commute, .meeting],
                brand: "COS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/dress_black_askirt.png",
                category: .dress, subCategory: "黑色A字裙",
                colors: ["黑色"], primaryColor: "黑色",
                material: "棉", styleTags: ["简约", "优雅"],
                seasons: [.spring, .autumn],
                occasions: [.commute, .date, .meeting],
                brand: "UNIQLO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bag_black_backpack.png",
                category: .dress, subCategory: "米色百褶裙",
                colors: ["米色"], primaryColor: "米色",
                material: "化纤", styleTags: ["甜美", "优雅"],
                seasons: [.spring, .summer],
                occasions: [.date, .casual],
                brand: "MUJI"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/dress_beige_pleated.png",
                category: .dress, subCategory: "格纹半身裙",
                colors: ["灰色", "黑色"], primaryColor: "灰色",
                material: "羊毛", styleTags: ["复古", "优雅"],
                seasons: [.autumn, .winter],
                occasions: [.commute, .date, .meeting],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/dress_grey_check.png",
                category: .dress, subCategory: "黑色包臀裙",
                colors: ["黑色"], primaryColor: "黑色",
                material: "化纤", styleTags: ["优雅", "商务"],
                seasons: [.spring, .autumn],
                occasions: [.meeting, .clientVisit, .date],
                brand: "COS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/dress_black_pencil.png",
                category: .dress, subCategory: "牛仔半身裙",
                colors: ["蓝色"], primaryColor: "蓝色",
                material: "牛仔", styleTags: ["休闲", "街头"],
                seasons: [.spring, .summer],
                occasions: [.casual, .date],
                brand: "LEVI'S"
            ),

            // MARK: - 外套 (10件)
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/dress_denim_skirt.png",
                category: .outerwear, subCategory: "卡其风衣",
                colors: ["卡其色"], primaryColor: "卡其色",
                material: "棉", styleTags: ["商务", "优雅"],
                seasons: [.spring, .autumn],
                occasions: [.commute, .meeting, .date],
                brand: "BURBERRY"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_khaki_trench.png",
                category: .outerwear, subCategory: "黑色西装外套",
                colors: ["黑色"], primaryColor: "黑色",
                material: "羊毛", styleTags: ["商务", "优雅"],
                seasons: [.spring, .autumn, .winter],
                occasions: [.meeting, .clientVisit],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_black_blazer.png",
                category: .outerwear, subCategory: "灰色西装外套",
                colors: ["灰色"], primaryColor: "灰色",
                material: "羊毛", styleTags: ["商务", "简约"],
                seasons: [.spring, .autumn],
                occasions: [.meeting, .commute],
                brand: "COS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_grey_blazer.png",
                category: .outerwear, subCategory: "蓝色牛仔夹克",
                colors: ["蓝色"], primaryColor: "蓝色",
                material: "牛仔", styleTags: ["休闲", "街头", "复古"],
                seasons: [.spring, .autumn],
                occasions: [.casual, .date],
                brand: "LEVI'S"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_denim_jacket.png",
                category: .outerwear, subCategory: "黑色皮衣",
                colors: ["黑色"], primaryColor: "黑色",
                material: "皮", styleTags: ["街头", "复古"],
                seasons: [.autumn, .winter],
                occasions: [.casual, .date],
                brand: "ALLSAINTS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_black_leather.png",
                category: .outerwear, subCategory: "黑色大衣",
                colors: ["黑色"], primaryColor: "黑色",
                material: "羊毛", styleTags: ["优雅", "商务"],
                seasons: [.winter],
                occasions: [.commute, .meeting, .date],
                brand: "COS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_black_coat.png",
                category: .outerwear, subCategory: "驼色大衣",
                colors: ["卡其色"], primaryColor: "卡其色",
                material: "羊毛", styleTags: ["优雅", "商务"],
                seasons: [.winter],
                occasions: [.commute, .meeting, .date],
                brand: "MAXMARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_camel_coat.png",
                category: .outerwear, subCategory: "黑色羽绒服",
                colors: ["黑色"], primaryColor: "黑色",
                material: "化纤", styleTags: ["简约", "休闲"],
                seasons: [.winter],
                occasions: [.commute, .casual],
                brand: "UNIQLO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_black_puffer.png",
                category: .outerwear, subCategory: "米色针织开衫",
                colors: ["米色"], primaryColor: "米色",
                material: "羊毛", styleTags: ["优雅", "甜美"],
                seasons: [.spring, .autumn],
                occasions: [.date, .casual, .commute],
                brand: "MUJI"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_beige_cardigan.png",
                category: .outerwear, subCategory: "黑色棒球夹克",
                colors: ["黑色"], primaryColor: "黑色",
                material: "化纤", styleTags: ["街头", "运动"],
                seasons: [.spring, .autumn],
                occasions: [.casual, .sport],
                brand: "NIKE"
            ),

            // MARK: - 连体 (2件)
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/outer_black_bomber.png",
                category: .jumpsuit, subCategory: "黑色连体裤",
                colors: ["黑色"], primaryColor: "黑色",
                material: "化纤", styleTags: ["优雅", "简约"],
                seasons: [.spring, .summer],
                occasions: [.date, .meeting, .commute],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/jumpsuit_black.png",
                category: .jumpsuit, subCategory: "牛仔背带裤",
                colors: ["蓝色"], primaryColor: "蓝色",
                material: "牛仔", styleTags: ["休闲", "复古"],
                seasons: [.spring, .summer],
                occasions: [.casual, .date],
                brand: "LEVI'S"
            ),

            // MARK: - 鞋 (8件)
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/jumpsuit_denim_dungaree.png",
                category: .shoes, subCategory: "白色运动鞋",
                colors: ["白色"], primaryColor: "白色",
                material: "皮", styleTags: ["简约", "休闲"],
                seasons: [.allSeason],
                occasions: [.casual, .commute, .sport],
                brand: "NIKE"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/shoes_white_sneakers.png",
                category: .shoes, subCategory: "黑色皮鞋",
                colors: ["黑色"], primaryColor: "黑色",
                material: "皮", styleTags: ["商务", "优雅"],
                seasons: [.allSeason],
                occasions: [.meeting, .clientVisit, .commute],
                brand: "ECCO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/shoes_black_oxford.png",
                category: .shoes, subCategory: "棕色乐福鞋",
                colors: ["棕色"], primaryColor: "棕色",
                material: "皮", styleTags: ["商务", "休闲"],
                seasons: [.spring, .summer, .autumn],
                occasions: [.commute, .casual],
                brand: "ECCO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/shoes_brown_loafers.png",
                category: .shoes, subCategory: "黑色高跟鞋",
                colors: ["黑色"], primaryColor: "黑色",
                material: "皮", styleTags: ["优雅"],
                seasons: [.spring, .summer, .autumn],
                occasions: [.date, .meeting, .clientVisit],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/shoes_black_heels.png",
                category: .shoes, subCategory: "黑色短靴",
                colors: ["黑色"], primaryColor: "黑色",
                material: "皮", styleTags: ["休闲", "街头"],
                seasons: [.autumn, .winter],
                occasions: [.casual, .commute, .date],
                brand: "DR.MARTENS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/shoes_black_boots.png",
                category: .shoes, subCategory: "米色凉鞋",
                colors: ["米色"], primaryColor: "米色",
                material: "皮", styleTags: ["甜美", "休闲"],
                seasons: [.summer],
                occasions: [.casual, .date],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/shoes_beige_sandals.png",
                category: .shoes, subCategory: "黑色切尔西靴",
                colors: ["黑色"], primaryColor: "黑色",
                material: "皮", styleTags: ["简约", "优雅"],
                seasons: [.autumn, .winter],
                occasions: [.commute, .date, .meeting],
                brand: "COS"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/shoes_black_chelsea.png",
                category: .shoes, subCategory: "灰色跑鞋",
                colors: ["灰色"], primaryColor: "灰色",
                material: "网面", styleTags: ["运动", "休闲"],
                seasons: [.allSeason],
                occasions: [.sport, .casual],
                brand: "ASICS"
            ),

            // MARK: - 包 (6件)
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/shoes_grey_runners.png",
                category: .bag, subCategory: "黑色托特包",
                colors: ["黑色"], primaryColor: "黑色",
                material: "皮", styleTags: ["简约", "商务"],
                seasons: [.allSeason],
                occasions: [.commute, .meeting],
                brand: "COACH"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bag_black_tote.png",
                category: .bag, subCategory: "棕色托特包",
                colors: ["棕色"], primaryColor: "棕色",
                material: "皮", styleTags: ["休闲", "商务"],
                seasons: [.allSeason],
                occasions: [.commute, .casual],
                brand: "MADEWELL"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bag_brown_tote.png",
                category: .bag, subCategory: "黑色斜挎包",
                colors: ["黑色"], primaryColor: "黑色",
                material: "皮", styleTags: ["简约", "街头"],
                seasons: [.allSeason],
                occasions: [.casual, .date],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bag_black_crossbody.png",
                category: .bag, subCategory: "黑色双肩包",
                colors: ["黑色"], primaryColor: "黑色",
                material: "帆布", styleTags: ["休闲", "运动"],
                seasons: [.allSeason],
                occasions: [.casual, .sport, .commute],
                brand: "HERSCHEL"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bag_black_backpack.png",
                category: .bag, subCategory: "米色帆布托特包",
                colors: ["米色"], primaryColor: "米色",
                material: "帆布", styleTags: ["休闲", "简约"],
                seasons: [.spring, .summer],
                occasions: [.casual, .date],
                brand: "MUJI"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bag_beige_canvas.png",
                category: .bag, subCategory: "黑色手拿包",
                colors: ["黑色"], primaryColor: "黑色",
                material: "皮", styleTags: ["优雅"],
                seasons: [.allSeason],
                occasions: [.date, .meeting],
                brand: "COS"
            ),

            // MARK: - 配饰 (6件)
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/bag_black_clutch.png",
                category: .accessory, subCategory: "灰色羊绒围巾",
                colors: ["灰色"], primaryColor: "灰色",
                material: "羊绒", styleTags: ["简约", "优雅"],
                seasons: [.autumn, .winter],
                occasions: [.commute, .date, .meeting],
                brand: "MUJI"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/acc_grey_scarf.png",
                category: .accessory, subCategory: "黑色墨镜",
                colors: ["黑色"], primaryColor: "黑色",
                material: "金属", styleTags: ["简约", "街头"],
                seasons: [.spring, .summer],
                occasions: [.casual, .date],
                brand: "RAY-BAN"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/acc_black_sunglasses.png",
                category: .accessory, subCategory: "银色手表",
                colors: ["银色"], primaryColor: "银色",
                material: "金属", styleTags: ["商务", "优雅"],
                seasons: [.allSeason],
                occasions: [.commute, .meeting, .date],
                brand: "CASIO"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/acc_silver_watch.png",
                category: .accessory, subCategory: "珍珠项链",
                colors: ["白色"], primaryColor: "白色",
                material: "珍珠", styleTags: ["优雅", "甜美"],
                seasons: [.allSeason],
                occasions: [.date, .meeting],
                brand: "ZARA"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/acc_pearl_necklace.png",
                category: .accessory, subCategory: "黑色棒球帽",
                colors: ["黑色"], primaryColor: "黑色",
                material: "棉", styleTags: ["休闲", "街头"],
                seasons: [.spring, .summer],
                occasions: [.casual, .sport],
                brand: "NIKE"
            ),
            ClothingItem(
                userId: userId, imageURL: "https://vwtegbxzhkyynrblwjda.supabase.co/storage/v1/object/public/clothing-images/seed/acc_black_cap.png",
                category: .accessory, subCategory: "米色草帽",
                colors: ["米色"], primaryColor: "米色",
                material: "草编", styleTags: ["甜美", "休闲"],
                seasons: [.summer],
                occasions: [.casual, .date],
                brand: "MUJI"
            ),
        ]
    }
}
