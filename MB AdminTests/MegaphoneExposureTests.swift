import Foundation
import Testing
@testable import MB_Admin

@Suite("decodificação da exposição do megafone")
struct MegaphoneExposureTests {
    /// Recorte real da resposta de `GET /api/megaphones/v2`, do spec do Enjoei.
    static let exposureJSON = """
    {
      "product_id": 142963399,
      "original_price": 799,
      "price": 799,
      "price_to_increase_exposure": 351,
      "discount": "- 56%",
      "exposure": "reduced_for_free_or_maximum_after_discount",
      "plan_is_megaphoneable": true,
      "upgradeable_plan_id": 1,
      "should_offer_smart_price": null,
      "smart_price": { "lower_price": null, "upper_price": null }
    }
    """

    @Test("lê os campos que a aba de desconto usa, ignorando o resto")
    func decodificaExposicao() throws {
        let exposure = try JSONDecoder().decode(MegaphoneExposure.self, from: Data(Self.exposureJSON.utf8))

        #expect(exposure.productID == 142963399)
        #expect(exposure.kind == .reducedForFreeOrMaximumAfterDiscount)
        #expect(exposure.priceToIncreaseExposure == 351)
        #expect(exposure.discountLabel == "- 56%")
    }

    @Test("decodifica o envelope de vários produtos")
    func decodificaEnvelope() throws {
        let json = #"{"products": [\#(Self.exposureJSON)], "messages": [], "smart_price_content": null}"#

        let payload = try JSONDecoder().decode(MegaphoneExposuresPayload.self, from: Data(json.utf8))

        #expect(payload.products.count == 1)
        #expect(payload.products.first?.productID == 142963399)
    }

    @Test("um produto com exposure nulo não derruba o lote inteiro")
    func exposicaoNulaNaoDerrubaLote() throws {
        let nulo = #"{"product_id": 1, "exposure": null, "price_to_increase_exposure": null, "discount": null}"#
        let semCampo = #"{"product_id": 2}"#
        let foraDoFormato = #"{"product_id": 3, "exposure": 7, "price_to_increase_exposure": "351", "discount": 56}"#
        let json = #"{"products": [\#(Self.exposureJSON), \#(nulo), \#(semCampo), \#(foraDoFormato)]}"#

        let payload = try JSONDecoder().decode(MegaphoneExposuresPayload.self, from: Data(json.utf8))

        #expect(payload.products.map(\.productID) == [142963399, 1, 2, 3])
        #expect(payload.products[0].kind == .reducedForFreeOrMaximumAfterDiscount)
        #expect(payload.products[1].kind == .other(MegaphoneExposureKind.nullRawValue))
        #expect(payload.products[2].kind == .other(MegaphoneExposureKind.nullRawValue))
        #expect(payload.products[3].kind == .other(MegaphoneExposureKind.nonStringRawValue))
        #expect(payload.products[3].priceToIncreaseExposure == nil)
        #expect(payload.products[3].discountLabel == nil)
    }

    @Test("a exposição salva em disco volta igual")
    func codificaEDecodificaDeVolta() throws {
        let original = MegaphoneExposure(
            productID: 9, kind: .other(MegaphoneExposureKind.nullRawValue), priceToIncreaseExposure: 10, discountLabel: "- 5%"
        )
        let data = try JSONEncoder().encode(original)
        #expect(try JSONDecoder().decode(MegaphoneExposure.self, from: data) == original)
    }
}
