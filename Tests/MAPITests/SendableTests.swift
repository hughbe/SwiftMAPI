import XCTest
import MAPI

/// Compiles only while `T` is `Sendable`.
private func requireSendable<T: Sendable>(_: T.Type) {}

final class SendableTests: XCTestCase {
    /// If a type below stops being `Sendable`, this file stops compiling. These are the types other packages store
    /// (MsgReader keeps named properties, restrictions and rule actions), and the types they reach.
    func testKeyTypesAreSendable() {
        requireSendable(NamedProperty.self)
        requireSendable(NamedProperty.Kind.self)
        requireSendable(CommonlyUsedPropertySet.self)
        requireSendable(PropertyType.self)
        requireSendable(PropertyId.self)
        requireSendable(PropertyTag.self)
        requireSendable(PropertyValue.self)
        requireSendable(PropertyValue.Value.self)
        requireSendable(TaggedPropertyValue.self)
        requireSendable(ServerId.self)
        requireSendable(Restriction.self)
        requireSendable(Restriction.Packet.self)
        requireSendable(Restriction.NotRestriction.self)
        requireSendable(Restriction.CommentRestriction.self)
        requireSendable(RuleAction.self)
        requireSendable(ActionBlock.self)
        requireSendable(ActionBlock.ActionData.self)
        requireSendable(ActionBlock.MoveCopyActionDataStandard.FolderEID.self)
        requireSendable(ActionBlock.ForwardDelegateActionData.self)
        requireSendable(RecurrencePattern.self)
        requireSendable(RecurrencePattern.PatternTypeSpecific.self)
        requireSendable(AdditionalRenEntryIdsEx.PersistElement.ElementData.self)
        requireSendable(SearchFolderDefinition.self)
        requireSendable((any EntryID).self)
        requireSendable((any StoreEntryIDWrappedProviderData).self)
        requireSendable((any SearchRestrictionData).self)
    }

    static var allTests = [
        ("testKeyTypesAreSendable", testKeyTypesAreSendable),
    ]
}
