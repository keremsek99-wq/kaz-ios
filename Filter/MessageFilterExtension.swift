import IdentityLookup

final class MessageFilterExtension: ILMessageFilterExtension {}

extension MessageFilterExtension: ILMessageFilterQueryHandling, ILMessageFilterCapabilitiesQueryHandling {
    // Apple en fazla beş alt klasöre izin veriyor.
    func handle(_ capabilitiesQueryRequest: ILMessageFilterCapabilitiesQueryRequest,
                context: ILMessageFilterExtensionContext,
                completion: @escaping (ILMessageFilterCapabilitiesQueryResponse) -> Void) {
        let yanit = ILMessageFilterCapabilitiesQueryResponse()
        yanit.transactionalSubActions = [
            .transactionalFinance, .transactionalOrders, .transactionalReminders,
            .transactionalCarrier, .transactionalPublicServices
        ]
        completion(yanit)
    }

    func handle(_ queryRequest: ILMessageFilterQueryRequest,
                context: ILMessageFilterExtensionContext,
                completion: @escaping (ILMessageFilterQueryResponse) -> Void) {
        let yanit = ILMessageFilterQueryResponse()
        yanit.action = .none // hata olursa mesaj gelen kutusunda kalır
        if let metin = queryRequest.messageBody,
           let k = KazMotoru.ortak.karar(gonderen: queryRequest.sender, metin: metin, ayarlar: .oku()) {
            switch k.klasor {
            case "Gereksiz": yanit.action = .junk
            case "Promosyonlar": yanit.action = .promotion
            case "İşlemler":
                yanit.action = .transaction
                yanit.subAction = Self.alt(k.alt)
            default: yanit.action = .allow
            }
        }
        completion(yanit)
    }

    private static func alt(_ ad: String) -> ILMessageFilterSubAction {
        switch ad {
        case "Finans": return .transactionalFinance
        case "Siparişler": return .transactionalOrders
        case "Hatırlatmalar": return .transactionalReminders
        case "Operatör": return .transactionalCarrier
        case "Kamu": return .transactionalPublicServices
        default: return .none
        }
    }
}
