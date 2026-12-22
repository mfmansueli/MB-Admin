import Foundation

/// Como o Enjoei classifica a exposição de um produto no megafone — decide se vale a pena oferecer
/// desconto pra alcançar exposição máxima. Valores documentados pelo próprio front do Enjoei
/// (módulo Vuex `megaphone`).
nonisolated enum MegaphoneExposureKind: Equatable, Sendable {
    /// Já tem exposição máxima de graça — megafona direto, sem mexer no preço.
    case maximumForFree
    /// Só alcança exposição máxima se der desconto.
    case maximumAfterDiscount
    /// De graça fica com exposição reduzida; com desconto vai pra máxima.
    case reducedForFreeOrMaximumAfterDiscount
    /// De graça só sobra exposição reduzida — não tem opção de desconto pra melhorar.
    case reducedForFree
    /// Exposição máxima de graça, mas só mudando de plano.
    case maximumForFreeAfterChangePlan
    /// Valor que o Enjoei ainda não documentou pra gente — não quebra a leitura do resto do lote.
    case other(String)

    /// A regra prática do spec: só esses dois casos "pedem" a decisão de desconto.
    var requiresDiscountDecision: Bool {
        switch self {
        case .maximumAfterDiscount, .reducedForFreeOrMaximumAfterDiscount: true
        case .maximumForFree, .reducedForFree, .maximumForFreeAfterChangePlan, .other: false
        }
    }
}

nonisolated extension MegaphoneExposureKind: Codable {
    /// Valor guardado em `.other` quando o Enjoei manda `exposure: null`.
    static let nullRawValue = "null"
    /// Valor guardado em `.other` quando `exposure` vem com um tipo que não é texto.
    static let nonStringRawValue = "nao_texto"

    init(from decoder: Decoder) throws {
        // Um produto com `exposure` nulo (ou fora do formato) não pode derrubar o lote: a leitura de
        // uma loja inteira falhava por um item só, e a aba "publicados" ficava vazia (loja Mary,
        // 2026-12-22).
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .other(Self.nullRawValue)
            return
        }
        guard let raw = try? container.decode(String.self) else {
            self = .other(Self.nonStringRawValue)
            return
        }
        switch raw {
        case "maximum_for_free": self = .maximumForFree
        case "maximum_after_discount": self = .maximumAfterDiscount
        case "reduced_for_free_or_maximum_after_discount": self = .reducedForFreeOrMaximumAfterDiscount
        case "reduced_for_free": self = .reducedForFree
        case "maximum_for_free_after_change_plan": self = .maximumForFreeAfterChangePlan
        default: self = .other(raw)
        }
    }

    /// Só usado pra persistir a lista carregada em disco — o Enjoei nunca recebe isso de volta.
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .maximumForFree: try container.encode("maximum_for_free")
        case .maximumAfterDiscount: try container.encode("maximum_after_discount")
        case .reducedForFreeOrMaximumAfterDiscount: try container.encode("reduced_for_free_or_maximum_after_discount")
        case .reducedForFree: try container.encode("reduced_for_free")
        case .maximumForFreeAfterChangePlan: try container.encode("maximum_for_free_after_change_plan")
        case .other(let raw): try container.encode(raw)
        }
    }
}
