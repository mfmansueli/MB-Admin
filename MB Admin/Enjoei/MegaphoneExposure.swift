import Foundation

/// Um item da resposta de `GET /api/megaphones/v2` — só os campos que a aba de desconto usa.
nonisolated struct MegaphoneExposure: Equatable, Sendable, Codable {
    let productID: Int
    let kind: MegaphoneExposureKind
    /// Preço sugerido (com desconto) pra alcançar exposição máxima, quando aplicável.
    let priceToIncreaseExposure: Double?
    /// Percentual do desconto sugerido, já formatado pelo Enjoei (ex.: `"- 56%"`).
    let discountLabel: String?

    private enum CodingKeys: String, CodingKey {
        case productID = "product_id"
        case kind = "exposure"
        case priceToIncreaseExposure = "price_to_increase_exposure"
        case discountLabel = "discount"
    }

    init(productID: Int, kind: MegaphoneExposureKind, priceToIncreaseExposure: Double?, discountLabel: String?) {
        self.productID = productID
        self.kind = kind
        self.priceToIncreaseExposure = priceToIncreaseExposure
        self.discountLabel = discountLabel
    }

    /// Só `product_id` é obrigatório: `exposure` ausente/nulo e campos opcionais em outro formato
    /// viram "sem informação" em vez de derrubar o lote inteiro (um item ruim esvaziava a loja).
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        productID = try container.decode(Int.self, forKey: .productID)
        kind = try container.decodeIfPresent(MegaphoneExposureKind.self, forKey: .kind)
            ?? .other(MegaphoneExposureKind.nullRawValue)
        priceToIncreaseExposure = try? container.decodeIfPresent(Double.self, forKey: .priceToIncreaseExposure)
        discountLabel = try? container.decodeIfPresent(String.self, forKey: .discountLabel)
    }
}
