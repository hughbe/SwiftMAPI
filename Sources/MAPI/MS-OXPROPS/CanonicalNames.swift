//
//  CanonicalNames.swift
//
//  Generated from the [MS-OXPROPS] canonical names in the documentation of PropertyId and NamedProperty's
//  known properties, by Scripts/generate-canonical-names.py.
//

public extension PropertyId {
    /// [MS-OXPROPS] The property's canonical name, such as "PidTagSubject": the name the specifications use. For an ID
    /// [MS-OXPROPS] gives more than one property, the first. Nil for properties with no documented name, such as PR_SECURITY.
    var canonicalName: String? {
        switch self {
        case .tagTemplateDataOrTagAcknowledgementMode: return "PidTagTemplateData"
        case .tagAlternateRecipientAllowed: return "PidTagAlternateRecipientAllowed"
        case .tagAuthorizingUsers: return "PidTagAuthorizingUsers"
        case .tagAutoForwardComment: return "PidTagAutoForwardComment"
        case .tagAutoForwarded: return "PidTagAutoForwarded"
        case .tagContentConfidentialityAlgorithmId: return "PidTagContentConfidentialityAlgorithmId"
        case .tagContentCorrelator: return "PidTagContentCorrelator"
        case .tagContentIdentifier: return "PidTagContentIdentifier"
        case .tagContentLength: return "PidTagContentLength"
        case .tagContentReturnRequested: return "PidTagContentReturnRequested"
        case .tagConversationKey: return "PidTagConversationKey"
        case .tagConversionEits: return "PidTagConversionEits"
        case .tagConversionWithLossProhibited: return "PidTagConversionWithLossProhibited"
        case .tagConvertedEits: return "PidTagConvertedEits"
        case .tagDeferredDeliveryTime: return "PidTagDeferredDeliveryTime"
        case .tagDeliverTime: return "PidTagDeliverTime"
        case .tagDiscardReason: return "PidTagDiscardReason"
        case .tagDisclosureOfRecipients: return "PidTagDisclosureOfRecipients"
        case .tagDistributionListExpansionHistory: return "PidTagDistributionListExpansionHistory"
        case .tagDistributionListExpansionProhibited: return "PidTagDistributionListExpansionProhibited"
        case .tagExpiryTime: return "PidTagExpiryTime"
        case .tagImplicitConversionProhibited: return "PidTagImplicitConversionProhibited"
        case .tagImportance: return "PidTagImportance"
        case .tagLatestDeliveryTime: return "PidTagLatestDeliveryTime"
        case .tagMessageClass: return "PidTagMessageClass"
        case .tagMessageDeliveryId: return "PidTagMessageDeliveryId"
        case .tagMessageSecurityLabel: return "PidTagMessageSecurityLabel"
        case .tagOriginallyIntendedRecipientName: return "PidTagOriginallyIntendedRecipientName"
        case .tagOriginalEits: return "PidTagOriginalEits"
        case .tagOriginatorCertificate: return "PidTagOriginatorCertificate"
        case .tagOriginatorDeliveryReportRequested: return "PidTagOriginatorDeliveryReportRequested"
        case .tagOriginatorReturnAddress: return "PidTagOriginatorReturnAddress"
        case .tagParentKey: return "PidTagParentKey"
        case .tagPriority: return "PidTagPriority"
        case .tagOriginCheck: return "PidTagOriginCheck"
        case .tagProofOfSubmissionRequested: return "PidTagProofOfSubmissionRequested"
        case .tagReadReceiptRequested: return "PidTagReadReceiptRequested"
        case .tagReceiptTime: return "PidTagReceiptTime"
        case .tagRecipientReassignmentProhibited: return "PidTagRecipientReassignmentProhibited"
        case .tagRedirectionHistory: return "PidTagRedirectionHistory"
        case .tagRelatedMessageIds: return "PidTagRelatedMessageIds"
        case .tagOriginalSensitivity: return "PidTagOriginalSensitivity"
        case .tagLanguages: return "PidTagLanguages"
        case .tagReplyTime: return "PidTagReplyTime"
        case .tagReportTag: return "PidTagReportTag"
        case .tagReportTime: return "PidTagReportTime"
        case .tagReturnedMessageid: return "PidTagReturnedMessageid"
        case .tagIncompleteCopy: return "PidTagIncompleteCopy"
        case .tagSensitivity: return "PidTagSensitivity"
        case .tagSubject: return "PidTagSubject"
        case .tagClientSubmitTime: return "PidTagClientSubmitTime"
        case .tagReportName: return "PidTagReportName"
        case .tagSentRepresentingSearchKey: return "PidTagSentRepresentingSearchKey"
        case .tagX400ContentType: return "PidTagX400ContentType"
        case .tagSubjectPrefix: return "PidTagSubjectPrefix"
        case .tagNonReceiptReason: return "PidTagNonReceiptReason"
        case .tagReceivedByEntryId: return "PidTagReceivedByEntryId"
        case .tagReceivedByName: return "PidTagReceivedByName"
        case .tagSentRepresentingEntryId: return "PidTagSentRepresentingEntryId"
        case .tagSentRepresentingName: return "PidTagSentRepresentingName"
        case .tagReceivedRepresentingEntryId: return "PidTagReceivedRepresentingEntryId"
        case .tagReceivedRepresentingName: return "PidTagReceivedRepresentingName"
        case .tagReportEntryId: return "PidTagReportEntryId"
        case .tagReadReceiptEntryId: return "PidTagReadReceiptEntryId"
        case .tagMessageSubmissionId: return "PidTagMessageSubmissionId"
        case .tagProviderSubmitTime: return "PidTagProviderSubmitTime"
        case .tagOriginalSubject: return "PidTagOriginalSubject"
        case .tagOriginalMessageClass: return "PidTagOriginalMessageClass"
        case .tagOriginalAuthorEntryId: return "PidTagOriginalAuthorEntryId"
        case .tagOriginalAuthorName: return "PidTagOriginalAuthorName"
        case .tagOriginalSubmitTime: return "PidTagOriginalSubmitTime"
        case .tagReplyRecipientEntries: return "PidTagReplyRecipientEntries"
        case .tagReplyRecipientNames: return "PidTagReplyRecipientNames"
        case .tagReceivedBySearchKey: return "PidTagReceivedBySearchKey"
        case .tagReceivedRepresentingSearchKey: return "PidTagReceivedRepresentingSearchKey"
        case .tagReadReceiptSearchKey: return "PidTagReadReceiptSearchKey"
        case .tagReportSearchKey: return "PidTagReportSearchKey"
        case .tagOriginalDeliveryTime: return "PidTagOriginalDeliveryTime"
        case .tagOriginalAuthorSearchKey: return "PidTagOriginalAuthorSearchKey"
        case .tagMessageToMe: return "PidTagMessageToMe"
        case .tagMessageCcMe: return "PidTagMessageCcMe"
        case .tagMessageRecipientMe: return "PidTagMessageRecipientMe"
        case .tagOriginalSenderName: return "PidTagOriginalSenderName"
        case .tagOriginalSenderEntryId: return "PidTagOriginalSenderEntryId"
        case .tagOriginalSenderSearchKey: return "PidTagOriginalSenderSearchKey"
        case .tagOriginalSentRepresentingName: return "PidTagOriginalSentRepresentingName"
        case .tagOriginalSentRepresentingEntryId: return "PidTagOriginalSentRepresentingEntryId"
        case .tagOriginalSentRepresentingSearchKey: return "PidTagOriginalSentRepresentingSearchKey"
        case .tagStartDate: return "PidTagStartDate"
        case .tagEndDate: return "PidTagEndDate"
        case .tagOwnerAppointmentId: return "PidTagOwnerAppointmentId"
        case .tagResponseRequested: return "PidTagResponseRequested"
        case .tagSentRepresentingAddressType: return "PidTagSentRepresentingAddressType"
        case .tagSentRepresentingEmailAddress: return "PidTagSentRepresentingEmailAddress"
        case .tagOriginalSenderAddressType: return "PidTagOriginalSenderAddressType"
        case .tagOriginalSenderEmailAddress: return "PidTagOriginalSenderEmailAddress"
        case .tagOriginalSentRepresentingAddressType: return "PidTagOriginalSentRepresentingAddressType"
        case .tagOriginalSentRepresentingEmailAddress: return "PidTagOriginalSentRepresentingEmailAddress"
        case .tagConversationTopic: return "PidTagConversationTopic"
        case .tagConversationIndex: return "PidTagConversationIndex"
        case .tagOriginalDisplayBcc: return "PidTagOriginalDisplayBcc"
        case .tagOriginalDisplayCc: return "PidTagOriginalDisplayCc"
        case .tagOriginalDisplayTo: return "PidTagOriginalDisplayTo"
        case .tagReceivedByAddressType: return "PidTagReceivedByAddressType"
        case .tagReceivedByEmailAddress: return "PidTagReceivedByEmailAddress"
        case .tagReceivedRepresentingAddressType: return "PidTagReceivedRepresentingAddressType"
        case .tagReceivedRepresentingEmailAddress: return "PidTagReceivedRepresentingEmailAddress"
        case .tagOriginalAuthorAddressType: return "PidTagOriginalAuthorAddressType"
        case .tagOriginalAuthorEmailAddress: return "PidTagOriginalAuthorEmailAddress"
        case .tagOriginallyIntendedRecipAddrtype: return "PidTagOriginallyIntendedRecipAddrtype"
        case .tagOriginallyIntendedRecipEmailAddress: return "PidTagOriginallyIntendedRecipEmailAddress"
        case .tagTransportMessageHeaders: return "PidTagTransportMessageHeaders"
        case .tagTnefCorrelationKey: return "PidTagTnefCorrelationKey"
        case .tagReportDisposition: return "PidTagReportDisposition"
        case .tagReportDispositionMode: return "PidTagReportDispositionMode"
        case .tagReportOriginalSender: return "PidTagReportOriginalSender"
        case .tagReportDispositionToNames: return "PidTagReportDispositionToNames"
        case .tagReportDispositionToEmailAddresses: return "PidTagReportDispositionToEmailAddresses"
        case .tagReportDispositionOptions: return "PidTagReportDispositionOptions"
        case .tagAddressBookRoomCapacity: return "PidTagAddressBookRoomCapacity"
        case .tagAddressBookRoomDescription: return "PidTagAddressBookRoomDescription"
        case .tagContentIntegrityCheck: return "PidTagContentIntegrityCheck"
        case .tagExplicitConversion: return "PidTagExplicitConversion"
        case .tagIpmReturnRequested: return "PidTagIpmReturnRequested"
        case .tagMessageToken: return "PidTagMessageToken"
        case .tagNonDeliveryReportReasonCode: return "PidTagNonDeliveryReportReasonCode"
        case .tagNonDeliveryReportDiagCode: return "PidTagNonDeliveryReportDiagCode"
        case .tagDeliveryPoint: return "PidTagDeliveryPoint"
        case .tagOriginatorNonDeliveryReportRequested: return "PidTagOriginatorNonDeliveryReportRequested"
        case .tagOriginatorRequestedAlternateRecipient: return "PidTagOriginatorRequestedAlternateRecipient"
        case .tagPhysicalRenditionAttributes: return "PidTagPhysicalRenditionAttributes"
        case .tagProofOfDelivery: return "PidTagProofOfDelivery"
        case .tagProofOfDeliveryRequested: return "PidTagProofOfDeliveryRequested"
        case .tagRecipientNumberForAdvice: return "PidTagRecipientNumberForAdvice"
        case .tagRecipientType: return "PidTagRecipientType"
        case .tagRegisteredMailType: return "PidTagRegisteredMailType"
        case .tagReplyRequested: return "PidTagReplyRequested"
        case .tagRequestedDeliveryMethod: return "PidTagRequestedDeliveryMethod"
        case .tagSenderEntryId: return "PidTagSenderEntryId"
        case .tagSenderName: return "PidTagSenderName"
        case .tagSupplementaryInfo: return "PidTagSupplementaryInfo"
        case .tagTypeOfX400User: return "PidTagTypeOfX400User"
        case .tagSenderSearchKey: return "PidTagSenderSearchKey"
        case .tagSenderAddressType: return "PidTagSenderAddressType"
        case .tagSenderEmailAddress: return "PidTagSenderEmailAddress"
        case .tagNonDeliveryReportStatusCode: return "PidTagNonDeliveryReportStatusCode"
        case .tagRemoteMessageTransferAgent: return "PidTagRemoteMessageTransferAgent"
        case .tagDeleteAfterSubmit: return "PidTagDeleteAfterSubmit"
        case .tagDisplayBcc: return "PidTagDisplayBcc"
        case .tagDisplayCc: return "PidTagDisplayCc"
        case .tagDisplayTo: return "PidTagDisplayTo"
        case .tagParentDisplay: return "PidTagParentDisplay"
        case .tagMessageDeliveryTime: return "PidTagMessageDeliveryTime"
        case .tagMessageFlags: return "PidTagMessageFlags"
        case .tagMessageSize: return "PidTagMessageSize"
        case .tagParentEntryId: return "PidTagParentEntryId"
        case .tagSentMailEntryId: return "PidTagSentMailEntryId"
        case .tagCorrelate: return "PidTagCorrelate"
        case .tagCorrelateMtsid: return "PidTagCorrelateMtsid"
        case .tagDiscreteValues: return "PidTagDiscreteValues"
        case .tagResponsibility: return "PidTagResponsibility"
        case .tagSpoolerStatus: return "PidTagSpoolerStatus"
        case .tagMessageRecipients: return "PidTagMessageRecipients"
        case .tagMessageAttachments: return "PidTagMessageAttachments"
        case .tagSubmitFlags: return "PidTagSubmitFlags"
        case .tagRecipientStatus: return "PidTagRecipientStatus"
        case .tagTransportKey: return "PidTagTransportKey"
        case .tagMessageStatus: return "PidTagMessageStatus"
        case .tagMessageDownloadTime: return "PidTagMessageDownloadTime"
        case .tagHasAttachments: return "PidTagHasAttachments"
        case .tagBodyCrc: return "PidTagBodyCrc"
        case .tagNormalizedSubject: return "PidTagNormalizedSubject"
        case .tagRtfInSync: return "PidTagRtfInSync"
        case .tagAttachSize: return "PidTagAttachSize"
        case .tagAttachNumber: return "PidTagAttachNumber"
        case .tagPreprocess: return "PidTagPreprocess"
        case .tagInternetArticleNumber: return "PidTagInternetArticleNumber"
        case .tagOriginatingMtaCertificate: return "PidTagOriginatingMtaCertificate"
        case .tagProofOfSubmission: return "PidTagProofOfSubmission"
        case .tagSecurityDescriptor: return "PidTagSecurityDescriptor"
        case .tagPrimarySendAccount: return "PidTagPrimarySendAccount"
        case .tagNextSendAcct: return "PidTagNextSendAcct"
        case .tagToDoItemFlags: return "PidTagToDoItemFlags"
        case .tagSwappedToDoStore: return "PidTagSwappedToDoStore"
        case .tagSwappedToDoData: return "PidTagSwappedToDoData"
        case .tagUrlCompNameSet: return "PidTagUrlCompNameSet"
        case .tagRead: return "PidTagRead"
        case .tagSecurityDescriptorAsXml: return "PidTagSecurityDescriptorAsXml"
        case .tagTrustSender: return "PidTagTrustSender"
        case .tagExchangeNTSecurityDescriptor: return "PidTagExchangeNTSecurityDescriptor"
        case .tagExtendedRuleMessageActions: return "PidTagExtendedRuleMessageActions"
        case .tagExtendedRuleMessageCondition: return "PidTagExtendedRuleMessageCondition"
        case .tagExtendedRuleSizeLimit: return "PidTagExtendedRuleSizeLimit"
        case .tagTnefUnprocessedProps: return "PidTagTnefUnprocessedProps"
        case .tagAccess: return "PidTagAccess"
        case .tagRowType: return "PidTagRowType"
        case .tagInstanceKey: return "PidTagInstanceKey"
        case .tagAccessLevel: return "PidTagAccessLevel"
        case .tagMappingSignature: return "PidTagMappingSignature"
        case .tagRecordKey: return "PidTagRecordKey"
        case .tagStoreRecordKey: return "PidTagStoreRecordKey"
        case .tagStoreEntryId: return "PidTagStoreEntryId"
        case .tagMiniIcon: return "PidTagMiniIcon"
        case .tagIcon: return "PidTagIcon"
        case .tagObjectType: return "PidTagObjectType"
        case .tagEntryId: return "PidTagEntryId"
        case .tagBody: return "PidTagBody"
        case .tagReportText: return "PidTagReportText"
        case .tagOriginatorAndDistributionListExpansionHistory: return "PidTagOriginatorAndDistributionListExpansionHistory"
        case .tagReportingDistributionListName: return "PidTagReportingDistributionListName"
        case .tagRtfSyncBodyCrc: return "PidTagRtfSyncBodyCrc"
        case .tagRtfSyncBodyCount: return "PidTagRtfSyncBodyCount"
        case .tagRtfSyncBodyTag: return "PidTagRtfSyncBodyTag"
        case .tagRtfCompressed: return "PidTagRtfCompressed"
        case .tagRtfSyncPrefixCount: return "PidTagRtfSyncPrefixCount"
        case .tagRtfSyncTrailingCount: return "PidTagRtfSyncTrailingCount"
        case .tagOriginallyIntendedRecipEntryId: return "PidTagOriginallyIntendedRecipEntryId"
        case .tagBodyHtml: return "PidTagBodyHtml"
        case .tagBodyContentLocation: return "PidTagBodyContentLocation"
        case .tagBodyContentId: return "PidTagBodyContentId"
        case .tagNativeBody: return "PidTagNativeBody"
        case .tagInternetApproved: return "PidTagInternetApproved"
        case .tagInternetControl: return "PidTagInternetControl"
        case .tagInternetDistribution: return "PidTagInternetDistribution"
        case .tagInternetFollowupTo: return "PidTagInternetFollowupTo"
        case .tagInternetLines: return "PidTagInternetLines"
        case .tagInternetMessageId: return "PidTagInternetMessageId"
        case .tagInternetOrganization: return "PidTagInternetOrganization"
        case .tagInternetNntpPath: return "PidTagInternetNntpPath"
        case .tagInternetReferences: return "PidTagInternetReferences"
        case .tagInReplyToId: return "PidTagInReplyToId"
        case .tagListHelp: return "PidTagListHelp"
        case .tagListSubscribe: return "PidTagListSubscribe"
        case .tagListUnsubscribe: return "PidTagListUnsubscribe"
        case .tagOriginalMessageId: return "PidTagOriginalMessageId"
        case .tagIconIndex: return "PidTagIconIndex"
        case .tagLastVerbExecuted: return "PidTagLastVerbExecuted"
        case .tagLastVerbExecutionTime: return "PidTagLastVerbExecutionTime"
        case .tagFlagStatus: return "PidTagFlagStatus"
        case .tagFlagCompleteTime: return "PidTagFlagCompleteTime"
        case .tagFollowupIcon: return "PidTagFollowupIcon"
        case .tagBlockStatus: return "PidTagBlockStatus"
        case .tagItemTemporaryflags: return "PidTagItemTemporaryflags"
        case .tagConflictItems: return "PidTagConflictItems"
        case .tagICalendarStartTime: return "PidTagICalendarStartTime"
        case .tagICalendarEndTime: return "PidTagICalendarEndTime"
        case .tagCdoRecurrenceid: return "PidTagCdoRecurrenceid"
        case .tagICalendarReminderNextTime: return "PidTagICalendarReminderNextTime"
        case .tagUrlComponentName: return "PidTagUrlComponentName"
        case .tagAttributeHidden: return "PidTagAttributeHidden"
        case .tagAttributeReadOnly: return "PidTagAttributeReadOnly"
        case .tagRowid: return "PidTagRowid"
        case .tagDisplayName: return "PidTagDisplayName"
        case .tagAddressType: return "PidTagAddressType"
        case .tagEmailAddress: return "PidTagEmailAddress"
        case .tagComment: return "PidTagComment"
        case .tagDepth: return "PidTagDepth"
        case .tagProviderDisplay: return "PidTagProviderDisplay"
        case .tagCreationTime: return "PidTagCreationTime"
        case .tagLastModificationTime: return "PidTagLastModificationTime"
        case .tagResourceFlags: return "PidTagResourceFlags"
        case .tagProviderDllName: return "PidTagProviderDllName"
        case .tagSearchKey: return "PidTagSearchKey"
        case .tagProviderUid: return "PidTagProviderUid"
        case .tagProviderOrdinal: return "PidTagProviderOrdinal"
        case .tagOriginalMessageEntryId: return "PidTagOriginalMessageEntryId"
        case .tagTargetEntryId: return "PidTagTargetEntryId"
        case .tagConversationId: return "PidTagConversationId"
        case .tagConversationIndexTracking: return "PidTagConversationIndexTracking"
        case .tagArchiveTag: return "PidTagArchiveTag"
        case .tagPolicyTag: return "PidTagPolicyTag"
        case .tagRetentionPeriod: return "PidTagRetentionPeriod"
        case .tagStartDateEtc: return "PidTagStartDateEtc"
        case .tagRetentionDate: return "PidTagRetentionDate"
        case .tagRetentionFlags: return "PidTagRetentionFlags"
        case .tagArchivePeriod: return "PidTagArchivePeriod"
        case .tagArchiveDate: return "PidTagArchiveDate"
        case .tagFormVersion: return "PidTagFormVersion"
        case .tagFormClassId: return "PidTagFormClassId"
        case .tagFormContactName: return "PidTagFormContactName"
        case .tagFormCategory: return "PidTagFormCategory"
        case .tagFormCategorySub: return "PidTagFormCategorySub"
        case .tagFormHostMap: return "PidTagFormHostMap"
        case .tagFormHidden: return "PidTagFormHidden"
        case .tagFormDesignerName: return "PidTagFormDesignerName"
        case .tagFormDesignerGuid: return "PidTagFormDesignerGuid"
        case .tagFormMessageBehavior: return "PidTagFormMessageBehavior"
        case .tagDefaultStore: return "PidTagDefaultStore"
        case .tagStoreSupportMask: return "PidTagStoreSupportMask"
        case .tagStoreState: return "PidTagStoreState"
        case .tagStoreUnicodeMask: return "PidTagStoreUnicodeMask"
        case .tagStoreProvider: return "PidTagStoreProvider"
        case .tagReceiveFolderSettings: return "PidTagReceiveFolderSettings"
        case .tagValidFolderMask: return "PidTagValidFolderMask"
        case .tagIpmSubTreeEntryId: return "PidTagIpmSubtreeEntryId"
        case .tagIpmOutboxEntryId: return "PidTagIpmOutboxEntryId"
        case .tagIpmWastebasketEntryId: return "PidTagIpmWastebasketEntryId"
        case .tagIpmSentMailEntryId: return "PidTagIpmSentMailEntryId"
        case .tagViewsEntryId: return "PidTagViewsEntryId"
        case .tagCommonViewsEntryId: return "PidTagCommonViewsEntryId"
        case .tagFinderEntryId: return "PidTagFinderEntryId"
        case .tagContainerFlags: return "PidTagContainerFlags"
        case .tagFolderType: return "PidTagFolderType"
        case .tagContentCount: return "PidTagContentCount"
        case .tagContentUnreadCount: return "PidTagContentUnreadCount"
        case .tagCreateTemplates: return "PidTagCreateTemplates"
        case .tagDetailsTable: return "PidTagDetailsTable"
        case .tagSearch: return "PidTagSearch"
        case .tagSelectable: return "PidTagSelectable"
        case .tagSubfolders: return "PidTagSubfolders"
        case .tagStatus: return "PidTagStatus"
        case .tagAnr: return "PidTagAnr"
        case .tagContainerHierarchy: return "PidTagContainerHierarchy"
        case .tagContainerContents: return "PidTagContainerContents"
        case .tagFolderAssociatedContents: return "PidTagFolderAssociatedContents"
        case .tagDefCreateDl: return "PidTagDefCreateDl"
        case .tagDefCreateMailuser: return "PidTagDefCreateMailuser"
        case .tagContainerClass: return "PidTagContainerClass"
        case .tagAbProviderId: return "PidTagAbProviderId"
        case .tagDefaultViewEntryId: return "PidTagDefaultViewEntryId"
        case .tagAssociatedContentCount: return "PidTagAssociatedContentCount"
        case .tagIpmAppointmentEntryId: return "PidTagIpmAppointmentEntryId"
        case .tagIpmContactEntryId: return "PidTagIpmContactEntryId"
        case .tagIpmJournalEntryId: return "PidTagIpmJournalEntryId"
        case .tagIpmNoteEntryId: return "PidTagIpmNoteEntryId"
        case .tagIpmTaskEntryId: return "PidTagIpmTaskEntryId"
        case .tagRemindersOnlineEntryId: return "PidTagRemindersOnlineEntryId"
        case .tagIpmDraftsEntryId: return "PidTagIpmDraftsEntryId"
        case .tagAdditionalRenEntryIds: return "PidTagAdditionalRenEntryIds"
        case .tagAdditionalRenEntryIdsEx: return "PidTagAdditionalRenEntryIdsEx"
        case .tagExtendedFolderFlags: return "PidTagExtendedFolderFlags"
        case .tagFolderWebViewInfo: return "PidTagFolderWebViewInfo"
        case .tagOrdinalMost: return "PidTagOrdinalMost"
        case .tagUserFields: return "PidTagUserFields"
        case .tagFreeBusyEntryIds: return "PidTagFreeBusyEntryIds"
        case .tagDefaultPostMessageClass: return "PidTagDefaultPostMessageClass"
        case .tagAttachEncoding: return "PidTagAttachEncoding"
        case .tagAttachExtension: return "PidTagAttachExtension"
        case .tagAttachFilename: return "PidTagAttachFilename"
        case .tagAttachMethod: return "PidTagAttachMethod"
        case .tagAttachLongFilename: return "PidTagAttachLongFilename"
        case .tagAttachPathname: return "PidTagAttachPathname"
        case .tagAttachRendering: return "PidTagAttachRendering"
        case .tagAttachTag: return "PidTagAttachTag"
        case .tagRenderingPosition: return "PidTagRenderingPosition"
        case .tagAttachTransportName: return "PidTagAttachTransportName"
        case .tagAttachLongPathname: return "PidTagAttachLongPathname"
        case .tagAttachMimeTag: return "PidTagAttachMimeTag"
        case .tagAttachAdditionalInformation: return "PidTagAttachAdditionalInformation"
        case .tagAttachMimeSequence: return "PidTagAttachMimeSequence"
        case .tagAttachContentBase: return "PidTagAttachContentBase"
        case .tagAttachContentId: return "PidTagAttachContentId"
        case .tagAttachContentLocation: return "PidTagAttachContentLocation"
        case .tagAttachFlags: return "PidTagAttachFlags"
        case .tagAttachPayloadProviderGuidString: return "PidTagAttachPayloadProviderGuidString"
        case .tagAttachPayloadClass: return "PidTagAttachPayloadClass"
        case .tagTextAttachmentCharset: return "PidTagTextAttachmentCharset"
        case .tagDisplayType: return "PidTagDisplayType"
        case .tagTemplateid: return "PidTagTemplateid"
        case .tagDisplayTypeEx: return "PidTagDisplayTypeEx"
        case .tagSmtpAddress: return "PidTagSmtpAddress"
        case .tagAddressBookDisplayNamePrintableOrTag7BitDisplayName: return "PidtagAddressBookDisplayNamePrintableOrTag7BitDisplayName"
        case .tagAccount: return "PidTagAccount"
        case .tagAlternateRecipient: return "PidTagAlternateRecipient"
        case .tagCallbackTelephoneNumber: return "PidTagCallbackTelephoneNumber"
        case .tagConversionProhibited: return "PidTagConversionProhibited"
        case .tagGeneration: return "PidTagGeneration"
        case .tagGivenName: return "PidTagGivenName"
        case .tagGovernmentIdNumber: return "PidTagGovernmentIdNumber"
        case .tagBusinessTelephoneNumber: return "PidTagBusinessTelephoneNumber"
        case .tagHomeTelephoneNumber: return "PidTagHomeTelephoneNumber"
        case .tagInitials: return "PidTagInitials"
        case .tagKeyword: return "PidTagKeyword"
        case .tagLanguage: return "PidTagLanguage"
        case .tagLocation: return "PidTagLocation"
        case .tagMailPermission: return "PidTagMailPermission"
        case .tagMessageHandlingSystemCommonName: return "PidTagMessageHandlingSystemCommonName"
        case .tagOrganizationalIdNumber: return "PidTagOrganizationalIdNumber"
        case .tagSurname: return "PidTagSurname"
        case .tagOriginalEntryId: return "PidTagOriginalEntryId"
        case .tagOriginalDisplayName: return "PidTagOriginalDisplayName"
        case .tagOriginalSearchKey: return "PidTagOriginalSearchKey"
        case .tagPostalAddress: return "PidTagPostalAddress"
        case .tagCompanyName: return "PidTagCompanyName"
        case .tagTitle: return "PidTagTitle"
        case .tagDepartmentName: return "PidTagDepartmentName"
        case .tagOfficeLocation: return "PidTagOfficeLocation"
        case .tagPrimaryTelephoneNumber: return "PidTagPrimaryTelephoneNumber"
        case .tagBusiness2TelephoneNumberOrTagBusiness2TelephoneNumbers: return "PidTagBusiness2TelephoneNumber"
        case .tagMobileTelephoneNumber: return "PidTagMobileTelephoneNumber"
        case .tagRadioTelephoneNumber: return "PidTagRadioTelephoneNumber"
        case .tagCarTelephoneNumber: return "PidTagCarTelephoneNumber"
        case .tagOtherTelephoneNumber: return "PidTagOtherTelephoneNumber"
        case .tagTransmittableDisplayName: return "PidTagTransmittableDisplayName"
        case .tagPagerTelephoneNumber: return "PidTagPagerTelephoneNumber"
        case .tagUserCertificate: return "PidTagUserCertificate"
        case .tagPrimaryFaxNumber: return "PidTagPrimaryFaxNumber"
        case .tagBusinessFaxNumber: return "PidTagBusinessFaxNumber"
        case .tagHomeFaxNumber: return "PidTagHomeFaxNumber"
        case .tagCountry: return "PidTagCountry"
        case .tagLocality: return "PidTagLocality"
        case .tagStateOrProvince: return "PidTagStateOrProvince"
        case .tagStreetAddress: return "PidTagStreetAddress"
        case .tagPostalCode: return "PidTagPostalCode"
        case .tagPostOfficeBox: return "PidTagPostOfficeBox"
        case .tagTelexNumber: return "PidTagTelexNumber"
        case .tagIsdnNumber: return "PidTagIsdnNumber"
        case .tagAssistantTelephoneNumber: return "PidTagAssistantTelephoneNumber"
        case .tagHome2TelephoneNumberOrTagHome2TelephoneNumbers: return "PidTagHome2TelephoneNumber"
        case .tagAssistant: return "PidTagAssistant"
        case .tagSendRichInfo: return "PidTagSendRichInfo"
        case .tagWeddingAnniversary: return "PidTagWeddingAnniversary"
        case .tagBirthday: return "PidTagBirthday"
        case .tagHobbies: return "PidTagHobbies"
        case .tagMiddleName: return "PidTagMiddleName"
        case .tagDisplayNamePrefix: return "PidTagDisplayNamePrefix"
        case .tagProfession: return "PidTagProfession"
        case .tagReferredByName: return "PidTagReferredByName"
        case .tagSpouseName: return "PidTagSpouseName"
        case .tagComputerNetworkName: return "PidTagComputerNetworkName"
        case .tagCustomerId: return "PidTagCustomerId"
        case .tagTelecommunicationsDeviceForDeafTelephoneNumber: return "PidTagTelecommunicationsDeviceForDeafTelephoneNumber"
        case .tagFtpSite: return "PidTagFtpSite"
        case .tagGender: return "PidTagGender"
        case .tagManagerName: return "PidTagManagerName"
        case .tagNickname: return "PidTagNickname"
        case .tagPersonalHomePage: return "PidTagPersonalHomePage"
        case .tagBusinessHomePage: return "PidTagBusinessHomePage"
        case .tagContactVersion: return "PidTagContactVersion"
        case .tagContactAddressTypes: return "PidTagContactAddressTypes"
        case .tagCompanyMainTelephoneNumber: return "PidTagCompanyMainTelephoneNumber"
        case .tagChildrensNames: return "PidTagChildrensNames"
        case .tagHomeAddressCity: return "PidTagHomeAddressCity"
        case .tagHomeAddressCountry: return "PidTagHomeAddressCountry"
        case .tagHomeAddressPostalCode: return "PidTagHomeAddressPostalCode"
        case .tagHomeAddressStateOrProvince: return "PidTagHomeAddressStateOrProvince"
        case .tagHomeAddressStreet: return "PidTagHomeAddressStreet"
        case .tagHomeAddressPostOfficeBox: return "PidTagHomeAddressPostOfficeBox"
        case .tagOtherAddressCity: return "PidTagOtherAddressCity"
        case .tagOtherAddressCountry: return "PidTagOtherAddressCountry"
        case .tagOtherAddressPostalCode: return "PidTagOtherAddressPostalCode"
        case .tagOtherAddressStateOrProvince: return "PidTagOtherAddressStateOrProvince"
        case .tagOtherAddressStreet: return "PidTagOtherAddressStreet"
        case .tagOtherAddressPostOfficeBox: return "PidTagOtherAddressPostOfficeBox"
        case .tagUserX509Certificate: return "PidTagUserX509Certificate"
        case .tagSendInternetEncoding: return "PidTagSendInternetEncoding"
        case .tagStoreProviders: return "PidTagStoreProviders"
        case .tagAbProviders: return "PidTagAbProviders"
        case .tagTransportProviders: return "PidTagTransportProviders"
        case .tagDefaultProfile: return "PidTagDefaultProfile"
        case .tagAbSearchPath: return "PidTagAbSearchPath"
        case .tagAbDefaultDir: return "PidTagAbDefaultDir"
        case .tagAbDefaultPab: return "PidTagAbDefaultPab"
        case .tagServiceName: return "PidTagServiceName"
        case .tagServiceDllName: return "PidTagServiceDllName"
        case .tagServiceEntryName: return "PidTagServiceEntryName"
        case .tagServiceUid: return "PidTagServiceUid"
        case .tagServiceExtraUids: return "PidTagServiceExtraUids"
        case .tagServiceSupportFiles: return "PidTagServiceSupportFiles"
        case .tagServiceDeleteFiles: return "PidTagServiceDeleteFiles"
        case .tagAbSearchPathUpdate: return "PidTagAbSearchPathUpdate"
        case .tagProfileName: return "PidTagProfileName"
        case .tagIdentityDisplay: return "PidTagIdentityDisplay"
        case .tagIdentityEntryId: return "PidTagIdentityEntryId"
        case .tagResourceMethods: return "PidTagResourceMethods"
        case .tagResourceType: return "PidTagResourceType"
        case .tagStatusCode: return "PidTagStatusCode"
        case .tagIdentitySearchKey: return "PidTagIdentitySearchKey"
        case .tagOwnStoreEntryId: return "PidTagOwnStoreEntryId"
        case .tagResourcePath: return "PidTagResourcePath"
        case .tagStatusString: return "PidTagStatusString"
        case .tagRemoteProgress: return "PidTagRemoteProgress"
        case .tagRemoteProgressText: return "PidTagRemoteProgressText"
        case .tagRemoteValidateOk: return "PidTagRemoteValidateOk"
        case .tagControlFlags: return "PidTagControlFlags"
        case .tagControlStructure: return "PidTagControlStructure"
        case .tagControlType: return "PidTagControlType"
        case .tagDeltaX: return "PidTagDeltaX"
        case .tagDeltaY: return "PidTagDeltaY"
        case .tagXCoordinate: return "PidTagXCoordinate"
        case .tagYCoordinate: return "PidTagYCoordinate"
        case .tagControlId: return "PidTagControlId"
        case .tagInitialDetailsPane: return "PidTagInitialDetailsPane"
        case .tagInternetCodepage: return "PidTagInternetCodepage"
        case .tagAutoResponseSuppress: return "PidTagAutoResponseSuppress"
        case .tagAccessControlListData: return "PidTagAccessControlListData"
        case .tagRulesTable: return "PidTagRulesTable"
        case .tagDelegatedByRule: return "PidTagDelegatedByRule"
        case .tagResolveMethod: return "PidTagResolveMethod"
        case .tagHasDeferredActionMessages: return "PidTagHasDeferredActionMessages"
        case .tagDeferredSendNumber: return "PidTagDeferredSendNumber"
        case .tagDeferredSendUnits: return "PidTagDeferredSendUnits"
        case .tagExpiryNumber: return "PidTagExpiryNumber"
        case .tagExpiryUnits: return "PidTagExpiryUnits"
        case .tagDeferredSendTime: return "PidTagDeferredSendTime"
        case .tagConflictEntryId: return "PidTagConflictEntryId"
        case .tagMessageLocaleId: return "PidTagMessageLocaleId"
        case .tagCreatorName: return "PidTagCreatorName"
        case .tagCreatorEntryId: return "PidTagCreatorEntryId"
        case .tagLastModifierName: return "PidTagLastModifierName"
        case .tagLastModifierEntryId: return "PidTagLastModifierEntryId"
        case .tagMessageCodepage: return "PidTagMessageCodepage"
        case .tagNewAttach: return "PidTagNewAttach"
        case .tagStartEmbed: return "PidTagStartEmbed"
        case .tagEndEmbed: return "PidTagEndEmbed"
        case .tagStartRecip: return "PidTagStartRecip"
        case .tagEndToRecip: return "PidTagEndToRecip"
        case .tagStartTopFld: return "PidTagStartTopFld"
        case .tagStartSubF: return "PidTagStartSubFld"
        case .tagEndFolder: return "PidTagEndFolder"
        case .tagStartMessage: return "PidTagStartMessage"
        case .tagEndMessage: return "PidTagEndMessage"
        case .tagEndAttach: return "PidTagEndAttach"
        case .tagEcWarning: return "PidTagEcWarning"
        case .tagStartFAIMsg: return "PidTagStartFAIMsg"
        case .tagNewFXFolder: return "PidTagNewFXFolder"
        case .tagIncrSyncChg: return "PidTagIncrSyncChg"
        case .tagIncrSyncDel: return "PidTagIncrSyncDel"
        case .tagIncrSyncEnd: return "PidTagIncrSyncEnd"
        case .tagIncrSyncMessage: return "PidTagIncrSyncMessage"
        case .tagFXDelProp: return "PidTagFXDelProp"
        case .tagIdsetGiven: return "PidTagIdsetGiven"
        case .tagFXErrorInfo: return "PidTagFXErrorInfo"
        case .tagSenderFlags: return "PidTagSenderFlags"
        case .tagSentRepresentingFlags: return "PidTagSentRepresentingFlags"
        case .tagReceivedByFlags: return "PidTagReceivedByFlags"
        case .tagReceivedRepresentingFlags: return "PidTagReceivedRepresentingFlags"
        case .tagIdsetSoftDeleted: return "PidTagIdsetSoftDeleted"
        case .tagCreatorAddressType: return "PidTagCreatorAddressType"
        case .tagCreatorEmailAddress: return "PidTagCreatorEmailAddress"
        case .tagReadReceiptAddressType: return "PidTagReadReceiptAddressType"
        case .tagReadReceiptEmailAddress: return "PidTagReadReceiptEmailAddress"
        case .tagReadReceiptName: return "PidTagReadReceiptName"
        case .tagIdsetRead: return "PidTagIdsetRead"
        case .tagIdsetUnread: return "PidTagIdsetUnread"
        case .tagIncrSyncRead: return "PidTagIncrSyncRead"
        case .tagSenderSimpleDisplayName: return "PidTagSenderSimpleDisplayName"
        case .tagSentRepresentingSimpleDisplayName: return "PidTagSentRepresentingSimpleDisplayName"
        case .tagCreatorSimpleDisplayName: return "PidTagCreatorSimpleDisplayName"
        case .tagLastModifierSimpleDisplayName: return "PidTagLastModifierSimpleDisplayName"
        case .tagIncrSyncStateBegin: return "PidTagIncrSyncStateBegin"
        case .tagIncrSyncStateEnd: return "PidTagIncrSyncStateEnd"
        case .tagIncrSyncProgressMode: return "PidTagIncrSyncProgressMode"
        case .tagIncrSyncProgressPerMsg: return "PidTagIncrSyncProgressPerMsg"
        case .tagContentFilterSpamConfidenceLevel: return "PidTagContentFilterSpamConfidenceLevel"
        case .tagSenderIdStatus: return "PidTagSenderIdStatus"
        case .tagIncrementalSyncMessagePartial: return "PidTagIncrementalSyncMessagePartial"
        case .tagIncrSyncGroupInfo: return "PidTagIncrSyncGroupInfo"
        case .tagIncrSyncGroupId: return "PidTagIncrSyncGroupId"
        case .tagIncrSyncChgPartial: return "PidTagIncrSyncChgPartial"
        case .tagHierRev: return "PidTagHierRev"
        case .tagPurportedSenderDomain: return "PidTagPurportedSenderDomain"
        case .tagContentFilterPhishingConfidenceLevel: return "PidTagContentFilterPhishingConfidenceLevel"
        case .tagInternetMailOverrideFormat: return "PidTagInternetMailOverrideFormat"
        case .tagMessageEditorFormat: return "PidTagMessageEditorFormat"
        case .tagSenderSmtpAddress: return "PidTagSenderSmtpAddress"
        case .tagSentRepresentingSmtpAddress: return "PidTagSentRepresentingSmtpAddress"
        case .tagReadReceiptSmtpAddress: return "PidTagReadReceiptSmtpAddress"
        case .tagReceivedBySmtpAddress: return "PidTagReceivedBySmtpAddress"
        case .tagReceivedRepresentingSmtpAddress: return "PidTagReceivedRepresentingSmtpAddress"
        case .tagRecipientResourceState: return "PidTagRecipientResourceState"
        case .tagRecipientOrder: return "PidTagRecipientOrder"
        case .tagRecipientProposed: return "PidTagRecipientProposed"
        case .tagRecipientProposedStartTime: return "PidTagRecipientProposedStartTime"
        case .tagRecipientProposedEndTime: return "PidTagRecipientProposedEndTime"
        case .tagRecipientDisplayName: return "PidTagRecipientDisplayName"
        case .tagRecipientEntryId: return "PidTagRecipientEntryId"
        case .tagRecipientTrackStatusTime: return "PidTagRecipientTrackStatusTime"
        case .tagRecipientFlags: return "PidTagRecipientFlags"
        case .tagRecipientTrackStatus: return "PidTagRecipientTrackStatus"
        case .tagJunkIncludeContacts: return "PidTagJunkIncludeContacts"
        case .tagJunkThreshold: return "PidTagJunkThreshold"
        case .tagJunkPermanentlyDelete: return "PidTagJunkPermanentlyDelete"
        case .tagJunkAddRecipientsToSafeSendersList: return "PidTagJunkAddRecipientsToSafeSendersList"
        case .tagJunkPhishingEnableLinks: return "PidTagJunkPhishingEnableLinks"
        case .tagMimeSkeleton: return "PidTagMimeSkeleton"
        case .tagReplyTemplateId: return "PidTagReplyTemplateId"
        case .tagSecureSubmitFlags: return "PidTagSecureSubmitFlags"
        case .tagSourceKey: return "PidTagSourceKey"
        case .tagParentSourceKey: return "PidTagParentSourceKey"
        case .tagChangeKey: return "PidTagChangeKey"
        case .tagPredecessorChangeList: return "PidTagPredecessorChangeList"
        case .tagRuleMessageState: return "PidTagRuleMessageState"
        case .tagRuleMessageUserFlags: return "PidTagRuleMessageUserFlags"
        case .tagRuleMessageProvider: return "PidTagRuleMessageProvider"
        case .tagRuleMessageName: return "PidTagRuleMessageName"
        case .tagRuleMessageLevel: return "PidTagRuleMessageLevel"
        case .tagRuleMessageProviderData: return "PidTagRuleMessageProviderData"
        case .tagRuleMsgActions: return "PidTagRuleMsgActions"
        case .tagRuleMsgCondition: return "PidTagRuleMsgCondition"
        case .tagRuleMessageSequence: return "PidTagRuleMessageSequence"
        case .tagContactAddressBookFolderEntryId: return "PidTagContactAddressBookFolderEntryId"
        case .tagUserEntryId: return "PidTagUserEntryId"
        case .tagMailboxOwnerEntryId: return "PidTagMailboxOwnerEntryId"
        case .tagMailboxOwnerName: return "PidTagMailboxOwnerName"
        case .tagOutOfOfficeState: return "PidTagOutOfOfficeState"
        case .tagNonIpmSubtreeEntryId: return "PidTagNonIpmSubtreeEntryId"
        case .tagContactAddressBookStoreSupportMasks: return "PidTagContactAddressBookStoreSupportMasks"
        case .tagRpcOverHttpProxyServer: return "PidTagRpcOverHttpProxyServer"
        case .tagRpcOverHttpFlags: return "PidTagRpcOverHttpFlags"
        case .tagContactAddressBookDisplayNames: return "PidTagContactAddressBookDisplayNames"
        case .tagRpcOverHttpProxyPrincipalName: return "PidTagRpcOverHttpProxyPrincipalName"
        case .tagContactAddressBookStoreEntryIds: return "PidTagContactAddressBookStoreEntryIds"
        case .tagRpcOverHttpProxyAuthScheme: return "PidTagRpcOverHttpProxyAuthScheme"
        case .tagSerializedReplidGuidMapOrPR_FOLDER_CHILD_COUNT: return "PidTagSerializedReplidGuidMap"
        case .tagRights: return "PidTagRights"
        case .tagHasRules: return "PidTagHasRules"
        case .tagAddressBookEntryId: return "PidTagAddressBookEntryId"
        case .tagHierarchyChangeNumber: return "PidTagHierarchyChangeNumber"
        case .tagClientActions: return "PidTagClientActions"
        case .tagDamOriginalEntryId: return "PidTagDamOriginalEntryId"
        case .tagDamBackPatched: return "PidTagDamBackPatched"
        case .tagRuleError: return "PidTagRuleError"
        case .tagRuleActionType: return "PidTagRuleActionType"
        case .tagHasNamedProperties: return "PidTagHasNamedProperties"
        case .tagRuleActionNumber: return "PidTagRuleActionNumber"
        case .tagRuleFolderEntryId: return "PidTagRuleFolderEntryId"
        case .tagRecipientNumber: return "PidTagRecipientNumber"
        case .tagProhibitReceiveQuota: return "PidTagProhibitReceiveQuota"
        case .tagInConflict: return "PidTagInConflict"
        case .tagMaximumSubmitMessageSize: return "PidTagMaximumSubmitMessageSize"
        case .tagProhibitSendQuota: return "PidTagProhibitSendQuota"
        case .tagMemberId: return "PidTagMemberId"
        case .tagMemberName: return "PidTagMemberName"
        case .tagMemberRights: return "PidTagMemberRights"
        case .tagRuleId: return "PidTagRuleId"
        case .tagRuleIds: return "PidTagRuleIds"
        case .tagRuleSequence: return "PidTagRuleSequence"
        case .tagRuleState: return "PidTagRuleState"
        case .tagRuleUserFlags: return "PidTagRuleUserFlags"
        case .tagRuleCondition: return "PidTagRuleCondition"
        case .tagRuleActions: return "PidTagRuleActions"
        case .tagRuleProvider: return "PidTagRuleProvider"
        case .tagRuleName: return "PidTagRuleName"
        case .tagRuleLevel: return "PidTagRuleLevel"
        case .tagRuleProviderData: return "PidTagRuleProviderData"
        case .tagDeletedOn: return "PidTagDeletedOn"
        case .tagLocaleId: return "PidTagLocaleId"
        case .tagFolderFlags: return "PidTagFolderFlags"
        case .tagCodePageId: return "PidTagCodePageId"
        case .tagAddressBookManageDistributionList: return "PidTagAddressBookManageDistributionList"
        case .tagSortLocaleId: return "PidTagSortLocaleId"
        case .tagUrlName: return "PidTagUrlName"
        case .tagSubfolder: return "PidTagSubfolder"
        case .tagLocalCommitTime: return "PidTagLocalCommitTime"
        case .tagLocalCommitTimeMax: return "PidTagLocalCommitTimeMax"
        case .tagDeletedCountTotal: return "PidTagDeletedCountTotal"
        case .tagFlatUrlName: return "PidTagFlatUrlName"
        case .tagSentMailSvrEID: return "PidTagSentMailSvrEID"
        case .tagDeferredActionMessageOriginalEntryId: return "PidTagDeferredActionMessageOriginalEntryId"
        case .tagFolderId: return "PidTagFolderId"
        case .tagParentFolderId: return "PidTagParentFolderId"
        case .tagMid: return "PidTagMid"
        case .tagInstID: return "PidTagInstID"
        case .tagInstanceNum: return "PidTagInstanceNum"
        case .tagAddressBookMessageId: return "PidTagAddressBookMessageId"
        case .tagPstConfigurationFlags: return "PidTagPstConfigurationFlags"
        case .tagPstPathHint: return "PidTagPstPathHint"
        case .tagIdsetExpired: return "PidTagIdsetExpired"
        case .tagCnsetSeen: return "PidTagCnsetSeen"
        case .tagChangeNumber: return "PidTagChangeNumber"
        case .tagAssociated: return "PidTagAssociated"
        case .tagCnsetRead: return "PidTagCnsetRead"
        case .tagCnsetSeenFAI: return "PidTagCnsetSeenFAI"
        case .tagIdsetDeleted: return "PidTagIdsetDeleted"
        case .tagOfflineAddressBookName: return "PidTagOfflineAddressBookName"
        case .tagOfflineAddressBookSequenceOrTagVoiceMessageDuration: return "PidTagOfflineAddressBookSequence"
        case .tagOfflineAddressBookContainerGuidOrTagRwRulesStreamOrTagSenderTelephoneNumber: return "PidTagOfflineAddressBookContainerGuid"
        case .tagOfflineAddressBookMessageClassOrTagVoiceMessageSenderName: return "PidTagOfflineAddressBookMessageClass"
        case .tagFaxNumberOfPagesOrTagOfflineAddressBookDistinguishedName: return "PidTagFaxNumberOfPages"
        case .tagOfflineAddressBookTruncatedPropertiesOrTagVoiceMessageAttachmentOrder: return "PidTagOfflineAddressBookTruncatedProperties"
        case .tagCallId: return "PidTagCallId"
        case .tagReportingMessageTransferAgent: return "PidTagReportingMessageTransferAgent"
        case .tagSearchFolderLastUsed: return "PidTagSearchFolderLastUsed"
        case .tagSearchFolderExpiration: return "PidTagSearchFolderExpiration"
        case .tagScheduleInfoResourceTypeOrTagSearchFolderTemplateId: return "PidTagScheduleInfoResourceType"
        case .tagSearchFolderIdOrTagScheduleInfoDelegatorWantsCopyOrTagWlinkGroupHeaderID: return "PidTagSearchFolderId"
        case .tagScheduleInfoDontMailDelegates: return "PidTagScheduleInfoDontMailDelegates"
        case .tagSearchFolderRecreateInfoOrTagScheduleInfoDelegateNames: return "PidTagSearchFolderRecreateInfo"
        case .tagScheduleInfoDelegateEntryIdsOrTagSearchFolderDefinition: return "PidTagScheduleInfoDelegateEntryIds"
        case .tagGatewayNeedsToRefreshOrTagSearchFolderStorageType: return "PidTagGatewayNeedsToRefresh"
        case .tagFreeBusyPublishStartOrTagSearchFolderTagOrTagWlinkSaveStamp: return "PidTagFreeBusyPublishStart"
        case .tagFreeBusyPublishEndOrTagSearchFolderEfpFlags: return "PidTagFreeBusyPublishEnd"
        case .tagFreeBusyMessageEmailAddressOrTagWlinkType: return "PidTagFreeBusyMessageEmailAddress"
        case .tagScheduleInfoDelegateNamesWOrTagWlinkFlags: return "PidTagScheduleInfoDelegateNamesW"
        case .tagScheduleInfoDelegatorWantsInfoOrTagWlinkOrdinal: return "PidTagScheduleInfoDelegatorWantsInfo"
        case .tagWlinkEntryId: return "PidTagWlinkEntryId"
        case .tagWlinkRecordKey: return "PidTagWlinkRecordKey"
        case .tagWlinkStoreEntryId: return "PidTagWlinkStoreEntryId"
        case .tagScheduleInfoMonthsMergedOrTagWlinkFolderType: return "PidTagScheduleInfoMonthsMerged"
        case .tagScheduleInfoFreeBusyMergedOrTagWlinkGroupClsid: return "PidTagScheduleInfoFreeBusyMerged"
        case .tagScheduleInfoMonthsTentativeOrTagWlinkGroupName: return "PidTagScheduleInfoMonthsTentative"
        case .tagScheduleInfoFreeBusyTentativeOrTagWlinkSection: return "PidTagScheduleInfoFreeBusyTentative"
        case .tagScheduleInfoMonthsBusyOrTagWlinkCalendarColor: return "PidTagScheduleInfoMonthsBusy"
        case .tagScheduleInfoFreeBusyBusyOrTagWlinkAddressBookEID: return "PidTagScheduleInfoFreeBusyBusy"
        case .tagScheduleInfoMonthsAway: return "PidTagScheduleInfoMonthsAway"
        case .tagScheduleInfoFreeBusyAway: return "PidTagScheduleInfoFreeBusyAway"
        case .tagFreeBusyRangeTimestamp: return "PidTagFreeBusyRangeTimestamp"
        case .tagFreeBusyCountMonths: return "PidTagFreeBusyCountMonths"
        case .tagScheduleInfoAppointmentTombstone: return "PidTagScheduleInfoAppointmentTombstone"
        case .tagDelegateFlags: return "PidTagDelegateFlags"
        case .tagScheduleInfoFreeBusy: return "PidTagScheduleInfoFreeBusy"
        case .tagScheduleInfoAutoAcceptAppointments: return "PidTagScheduleInfoAutoAcceptAppointments"
        case .tagScheduleInfoDisallowRecurringAppts: return "PidTagScheduleInfoDisallowRecurringAppts"
        case .tagScheduleInfoDisallowOverlappingAppts: return "PidTagScheduleInfoDisallowOverlappingAppts"
        case .tagWlinkClientID: return "PidTagWlinkClientID"
        case .tagWlinkAddressBookStoreEID: return "PidTagWlinkAddressBookStoreEID"
        case .tagWlinkROGroupType: return "PidTagWlinkROGroupType"
        case .tagViewDescriptorBinary: return "PidTagViewDescriptorBinary"
        case .tagViewDescriptorStrings: return "PidTagViewDescriptorStrings"
        case .tagViewDescriptorName: return "PidTagViewDescriptorName"
        case .tagViewDescriptorVersion: return "PidTagViewDescriptorVersion"
        case .tagRoamingDatatypes: return "PidTagRoamingDatatypes"
        case .tagRoamingDictionary: return "PidTagRoamingDictionary"
        case .tagRoamingXmlStream: return "PidTagRoamingXmlStream"
        case .tagRoamingBinary: return "PidTagRoamingBinary"
        case .tagOscSyncEnabled: return "PidTagOscSyncEnabled"
        case .tagProcessed: return "PidTagProcessed"
        case .tagExceptionReplaceTime: return "PidTagExceptionReplaceTime"
        case .tagAttachmentLinkId: return "PidTagAttachmentLinkId"
        case .tagExceptionStartTime: return "PidTagExceptionStartTime"
        case .tagExceptionEndTime: return "PidTagExceptionEndTime"
        case .tagAttachmentFlags: return "PidTagAttachmentFlags"
        case .tagAttachmentHidden: return "PidTagAttachmentHidden"
        case .tagAttachmentContactPhoto: return "PidTagAttachmentContactPhoto"
        case .tagAddressBookFolderPathname: return "PidTagAddressBookFolderPathname"
        case .tagAddressBookManagerOrTagAddressBookManagerDistinguishedName: return "PidTagAddressBookManagerDistinguishedName"
        case .tagAddressBookHomeMessageDatabase: return "PidTagAddressBookHomeMessageDatabase"
        case .tagAddressBookIsMemberOfDistributionList: return "PidTagAddressBookIsMemberOfDistributionList"
        case .tagAddressBookMember: return "PidTagAddressBookMember"
        case .tagAddressBookOwner: return "PidTagAddressBookOwner"
        case .tagAddressBookReports: return "PidTagAddressBookReports"
        case .tagAddressBookProxyAddresses: return "PidTagAddressBookProxyAddresses"
        case .tagAddressBookTargetAddress: return "PidTagAddressBookTargetAddress"
        case .tagAddressBookPublicDelegates: return "PidTagAddressBookPublicDelegates"
        case .tagAddressBookOwnerBackLink: return "PidTagAddressBookOwnerBackLink"
        case .tagAddressBookExtensionAttribute1: return "PidTagAddressBookExtensionAttribute1"
        case .tagAddressBookExtensionAttribute2: return "PidTagAddressBookExtensionAttribute2"
        case .tagAddressBookExtensionAttribute3: return "PidTagAddressBookExtensionAttribute3"
        case .tagAddressBookExtensionAttribute4: return "PidTagAddressBookExtensionAttribute4"
        case .tagAddressBookExtensionAttribute5: return "PidTagAddressBookExtensionAttribute5"
        case .tagAddressBookExtensionAttribute6: return "PidTagAddressBookExtensionAttribute6"
        case .tagAddressBookExtensionAttribute7: return "PidTagAddressBookExtensionAttribute7"
        case .tagAddressBookExtensionAttribute8: return "PidTagAddressBookExtensionAttribute8"
        case .tagAddressBookExtensionAttribute9: return "PidTagAddressBookExtensionAttribute9"
        case .tagAddressBookExtensionAttribute10: return "PidTagAddressBookExtensionAttribute10"
        case .tagAddressBookObjectDistinguishedName: return "PidTagAddressBookObjectDistinguishedName"
        case .tagAddressBookExtensionAttribute11: return "PidTagAddressBookExtensionAttribute11"
        case .tagAddressBookExtensionAttribute12: return "PidTagAddressBookExtensionAttribute12"
        case .tagAddressBookExtensionAttribute13: return "PidTagAddressBookExtensionAttribute13"
        case .tagAddressBookExtensionAttribute14: return "PidTagAddressBookExtensionAttribute14"
        case .tagAddressBookExtensionAttribute15: return "PidTagAddressBookExtensionAttribute15"
        case .tagAddressBookDeliveryContentLength: return "PidTagAddressBookDeliveryContentLength"
        case .tagAddressBookDistributionListMemberSubmitAccepted: return "PidTagAddressBookDistributionListMemberSubmitAccepted"
        case .tagAddressBookNetworkAddress: return "PidTagAddressBookNetworkAddress"
        case .tagAddressBookX509Certificate: return "PidTagAddressBookX509Certificate"
        case .tagAddressBookObjectGuid: return "PidTagAddressBookObjectGuid"
        case .tagAddressBookPhoneticGivenName: return "PidTagAddressBookPhoneticGivenName"
        case .tagAddressBookPhoneticSurname: return "PidTagAddressBookPhoneticSurname"
        case .tagAddressBookPhoneticDepartmentName: return "PidTagAddressBookPhoneticDepartmentName"
        case .tagAddressBookPhoneticCompanyName: return "PidTagAddressBookPhoneticCompanyName"
        case .tagAddressBookPhoneticDisplayName: return "PidTagAddressBookPhoneticDisplayName"
        case .tagAddressBookDisplayTypeExtended: return "PidTagAddressBookDisplayTypeExtended"
        case .tagAddressBookHierarchicalShowInDepartments: return "PidTagAddressBookHierarchicalShowInDepartments"
        case .tagAddressBookRoomContainers: return "PidTagAddressBookRoomContainers"
        case .tagAddressBookHierarchicalDepartmentMembers: return "PidTagAddressBookHierarchicalDepartmentMembers"
        case .tagAddressBookHierarchicalRootDepartment: return "PidTagAddressBookHierarchicalRootDepartment"
        case .tagAddressBookHierarchicalParentDepartment: return "PidTagAddressBookHierarchicalParentDepartment"
        case .tagAddressBookHierarchicalChildDepartments: return "PidTagAddressBookHierarchicalChildDepartments"
        case .tagThumbnailPhoto: return "PidTagThumbnailPhoto"
        case .tagAddressBookSeniorityIndex: return "PidTagAddressBookSeniorityIndex"
        case .tagAddressBookOrganizationalUnitRootDistinguishedName: return "PidTagAddressBookOrganizationalUnitRootDistinguishedName"
        case .tagAddressBookSenderHintTranslations: return "PidTagAddressBookSenderHintTranslations"
        case .tagAddressBookModerationEnabled: return "PidTagAddressBookModerationEnabled"
        case .tagSpokenName: return "PidTagSpokenName"
        case .tagAddressBookAuthorizedSenders: return "PidTagAddressBookAuthorizedSenders"
        case .tagAddressBookUnauthorizedSenders: return "PidTagAddressBookUnauthorizedSenders"
        case .tagAddressBookDistributionListMemberSubmitRejected: return "PidTagAddressBookDistributionListMemberSubmitRejected"
        case .tagAddressBookDistributionListRejectMessagesFromDLMembers: return "PidTagAddressBookDistributionListRejectMessagesFromDLMembers"
        case .tagAddressBookHierarchicalIsHierarchicalGroup: return "PidTagAddressBookHierarchicalIsHierarchicalGroup"
        case .tagAddressBookDistributionListMemberCount: return "PidTagAddressBookDistributionListMemberCount"
        case .tagAddressBookDistributionListExternalMemberCount: return "PidTagAddressBookDistributionListExternalMemberCount"
        case .tagAddressBookIsMaster: return "PidTagAddressBookIsMaster"
        case .tagAddressBookParentEntryId: return "PidTagAddressBookParentEntryId"
        case .tagAddressBookContainerId: return "PidTagAddressBookContainerId"
        default: return nil
        }
    }
}

public extension NamedProperty {
    /// [MS-OXPROPS] The property's canonical name, such as "PidLidAppointmentRecur", or nil if it has no documented name.
    var canonicalName: String? {
        return NamedProperty.canonicalNames[self]
    }

    /// Every named property SwiftMAPI knows that has a documented canonical name, with the name.
    static let canonicalNames: [NamedProperty: String] = Dictionary(knownProperties, uniquingKeysWith: { first, _ in first })

    private static let knownProperties: [(NamedProperty, String)] = [
        (.lidAddressBookProviderArrayType, "PidLidAddressBookProviderArrayType"),
        (.lidAddressBookProviderEmailList, "PidLidAddressBookProviderEmailList"),
        (.lidAddressCountryCode, "PidLidAddressCountryCode"),
        (.lidAgingDontAgeMe, "PidLidAgingDontAgeMe"),
        (.lidAllAttendeesString, "PidLidAllAttendeesString"),
        (.lidAllowExternalCheck, "PidLidAllowExternalCheck"),
        (.lidAnniversaryEventEntryId, "PidLidAnniversaryEventEntryId"),
        (.lidAppointmentAuxiliaryFlags, "PidLidAppointmentAuxiliaryFlags"),
        (.lidAppointmentColor, "PidLidAppointmentColor"),
        (.lidAppointmentCounterProposal, "PidLidAppointmentCounterProposal"),
        (.lidAppointmentDuration, "PidLidAppointmentDuration"),
        (.lidAppointmentEndDate, "PidLidAppointmentEndDate"),
        (.lidAppointmentEndTime, "PidLidAppointmentEndTime"),
        (.lidAppointmentEndWhole, "PidLidAppointmentEndWhole"),
        (.lidAppointmentLastSequence, "PidLidAppointmentLastSequence"),
        (.lidAppointmentMessageClass, "PidLidAppointmentMessageClass"),
        (.lidAppointmentNotAllowPropose, "PidLidAppointmentNotAllowPropose"),
        (.lidAppointmentProposalNumber, "PidLidAppointmentProposalNumber"),
        (.lidAppointmentProposedDuration, "PidLidAppointmentProposedDuration"),
        (.lidAppointmentProposedEndWhole, "PidLidAppointmentProposedEndWhole"),
        (.lidAppointmentProposedStartWhole, "PidLidAppointmentProposedStartWhole"),
        (.lidAppointmentRecur, "PidLidAppointmentRecur"),
        (.lidAppointmentReplyName, "PidLidAppointmentReplyName"),
        (.lidAppointmentReplyTime, "PidLidAppointmentReplyTime"),
        (.lidAppointmentSequence, "PidLidAppointmentSequence"),
        (.lidAppointmentSequenceTime, "PidLidAppointmentSequenceTime"),
        (.lidAppointmentStartDate, "PidLidAppointmentStartDate"),
        (.lidAppointmentStartTime, "PidLidAppointmentStartTime"),
        (.lidAppointmentStartWhole, "PidLidAppointmentStartWhole"),
        (.lidAppointmentStateFlags, "PidLidAppointmentStateFlags"),
        (.lidAppointmentSubType, "PidLidAppointmentSubType"),
        (.lidAppointmentTimeZoneDefinitionEndDisplay, "PidLidAppointmentTimeZoneDefinitionEndDisplay"),
        (.lidAppointmentTimeZoneDefinitionRecur, "PidLidAppointmentTimeZoneDefinitionRecur"),
        (.lidAppointmentTimeZoneDefinitionStartDisplay, "PidLidAppointmentTimeZoneDefinitionStartDisplay"),
        (.lidAppointmentUnsendableRecipients, "PidLidAppointmentUnsendableRecipients"),
        (.lidAppointmentUpdateTime, "PidLidAppointmentUpdateTime"),
        (.lidAttendeeCriticalChange, "PidLidAttendeeCriticalChange"),
        (.lidAutoFillLocation, "PidLidAutoFillLocation"),
        (.lidAutoLog, "PidLidAutoLog"),
        (.lidAutoProcessState, "PidLidAutoProcessState"),
        (.lidAutoStartCheck, "PidLidAutoStartCheck"),
        (.lidBilling, "PidLidBilling"),
        (.lidBirthdayEventEntryId, "PidLidBirthdayEventEntryId"),
        (.lidBirthdayLocal, "PidLidBirthdayLocal"),
        (.lidBusinessCardCardPicture, "PidLidBusinessCardCardPicture"),
        (.lidBusinessCardDisplayDefinition, "PidLidBusinessCardDisplayDefinition"),
        (.lidBusyStatus, "PidLidBusyStatus"),
        (.lidCalendarType, "PidLidCalendarType"),
        (.lidCategories, "PidLidCategories"),
        (.lidCcAttendeesString, "PidLidCcAttendeesString"),
        (.lidChangeHighlight, "PidLidChangeHighlight"),
        (.lidClassification, "PidLidClassification"),
        (.lidClassificationDescription, "PidLidClassificationDescription"),
        (.lidClassificationGuid, "PidLidClassificationGuid"),
        (.lidClassificationKeep, "PidLidClassificationKeep"),
        (.lidClassified, "PidLidClassified"),
        (.lidCleanGlobalObjectId, "PidLidCleanGlobalObjectId"),
        (.lidClientIntent, "PidLidClientIntent"),
        (.lidClipEnd, "PidLidClipEnd"),
        (.lidClipStart, "PidLidClipStart"),
        (.lidCollaborateDoc, "PidLidCollaborateDoc"),
        (.lidCommonEnd, "PidLidCommonEnd"),
        (.lidCommonStart, "PidLidCommonStart"),
        (.lidCompanies, "PidLidCompanies"),
        (.lidConferencingCheck, "PidLidConferencingCheck"),
        (.lidConferencingType, "PidLidConferencingType"),
        (.lidContactCharacterSet, "PidLidContactCharacterSet"),
        (.lidContactItemData, "PidLidContactItemData"),
        (.lidContactLinkedGlobalAddressListEntryId, "PidLidContactLinkedGlobalAddressListEntryId"),
        (.lidContactLinkEntry, "PidLidContactLinkEntry"),
        (.lidContactLinkGlobalAddressListLinkId, "PidLidContactLinkGlobalAddressListLinkId"),
        (.lidContactLinkGlobalAddressListLinkState, "PidLidContactLinkGlobalAddressListLinkState"),
        (.lidContactLinkLinkRejectHistory, "PidLidContactLinkLinkRejectHistory"),
        (.lidContactLinkName, "PidLidContactLinkName"),
        (.lidContactLinkSearchKey, "PidLidContactLinkSearchKey"),
        (.lidContactLinkSMTPAddressCache, "PidLidContactLinkSMTPAddressCache"),
        (.lidContacts, "PidLidContacts"),
        (.lidContactUserField1, "PidLidContactUserField1"),
        (.lidContactUserField2, "PidLidContactUserField2"),
        (.lidContactUserField3, "PidLidContactUserField3"),
        (.lidContactUserField4, "PidLidContactUserField4"),
        (.lidConversationActionLastAppliedTime, "PidLidConversationActionLastAppliedTime"),
        (.lidConversationActionMaxDeliveryTime, "PidLidConversationActionMaxDeliveryTime"),
        (.lidConversationActionMoveFolderEid, "PidLidConversationActionMoveFolderEid"),
        (.lidConversationActionMoveStoreEid, "PidLidConversationActionMoveStoreEid"),
        (.lidConversationActionVersion, "PidLidConversationActionVersion"),
        (.lidConversationProcessed, "PidLidConversationProcessed"),
        (.lidCurrentVersion, "PidLidCurrentVersion"),
        (.lidCurrentVersionName, "PidLidCurrentVersionName"),
        (.lidDayInterval, "PidLidDayInterval"),
        (.lidDayOfMonth, "PidLidDayOfMonth"),
        (.lidDelegateMail, "PidLidDelegateMail"),
        (.lidDepartment, "PidLidDepartment"),
        (.lidDirectory, "PidLidDirectory"),
        (.lidDistributionListChecksum, "PidLidDistributionListChecksum"),
        (.lidDistributionListMembers, "PidLidDistributionListMembers"),
        (.lidDistributionListName, "PidLidDistributionListName"),
        (.lidDistributionListOneOffMembers, "PidLidDistributionListOneOffMembers"),
        (.lidDistributionListStream, "PidLidDistributionListStream"),
        (.lidEmail1AddressType, "PidLidEmail1AddressType"),
        (.lidEmail1DisplayName, "PidLidEmail1DisplayName"),
        (.lidEmail1EmailAddress, "PidLidEmail1EmailAddress"),
        (.lidEmail1OriginalDisplayName, "PidLidEmail1OriginalDisplayName"),
        (.lidEmail1OriginalEntryId, "PidLidEmail1OriginalEntryId"),
        (.lidEmail2AddressType, "PidLidEmail2AddressType"),
        (.lidEmail2DisplayName, "PidLidEmail2DisplayName"),
        (.lidEmail2EmailAddress, "PidLidEmail2EmailAddress"),
        (.lidEmail2OriginalDisplayName, "PidLidEmail2OriginalDisplayName"),
        (.lidEmail2OriginalEntryId, "PidLidEmail2OriginalEntryId"),
        (.lidEmail3AddressType, "PidLidEmail3AddressType"),
        (.lidEmail3DisplayName, "PidLidEmail3DisplayName"),
        (.lidEmail3EmailAddress, "PidLidEmail3EmailAddress"),
        (.lidEmail3OriginalDisplayName, "PidLidEmail3OriginalDisplayName"),
        (.lidEmail3OriginalEntryId, "PidLidEmail3OriginalEntryId"),
        (.lidEndRecurrenceDate, "PidLidEndRecurrenceDate"),
        (.lidEndRecurrenceTime, "PidLidEndRecurrenceTime"),
        (.lidExceptionReplaceTime, "PidLidExceptionReplaceTime"),
        (.lidFax1AddressType, "PidLidFax1AddressType"),
        (.lidFax1EmailAddress, "PidLidFax1EmailAddress"),
        (.lidFax1OriginalDisplayName, "PidLidFax1OriginalDisplayName"),
        (.lidFax1OriginalEntryId, "PidLidFax1OriginalEntryId"),
        (.lidFax2AddressType, "PidLidFax2AddressType"),
        (.lidFax2EmailAddress, "PidLidFax2EmailAddress"),
        (.lidFax2OriginalDisplayName, "PidLidFax2OriginalDisplayName"),
        (.lidFax2OriginalEntryId, "PidLidFax2OriginalEntryId"),
        (.lidFax3AddressType, "PidLidFax3AddressType"),
        (.lidFax3EmailAddress, "PidLidFax3EmailAddress"),
        (.lidFax3OriginalDisplayName, "PidLidFax3OriginalDisplayName"),
        (.lidFax3OriginalEntryId, "PidLidFax3OriginalEntryId"),
        (.lidFExceptionalAttendees, "PidLidFExceptionalAttendees"),
        (.lidFExceptionalBody, "PidLidFExceptionalBody"),
        (.lidFileUnder, "PidLidFileUnder"),
        (.lidFileUnderId, "PidLidFileUnderId"),
        (.lidFileUnderList, "PidLidFileUnderList"),
        (.lidFInvited, "PidLidFInvited"),
        (.lidFlagRequest, "PidLidFlagRequest"),
        (.lidFlagString, "PidLidFlagString"),
        (.lidForwardInstance, "PidLidForwardInstance"),
        (.lidForwardNotificationRecipients, "PidLidForwardNotificationRecipients"),
        (.lidFOthersAppointment, "PidLidFOthersAppointment"),
        (.lidFreeBusyLocation, "PidLidFreeBusyLocation"),
        (.lidGlobalObjectId, "PidLidGlobalObjectId"),
        (.lidHasPicture, "PidLidHasPicture"),
        (.lidHomeAddress, "PidLidHomeAddress"),
        (.lidHomeAddressCountryCode, "PidLidHomeAddressCountryCode"),
        (.lidHtml, "PidLidHtml"),
        (.lidICalendarDayOfWeekMask, "PidLidICalendarDayOfWeekMask"),
        (.lidInboundICalStream, "PidLidInboundICalStream"),
        (.lidInfoPathFormName, "PidLidInfoPathFormName"),
        (.lidInstantMessagingAddress, "PidLidInstantMessagingAddress"),
        (.lidIntendedBusyStatus, "PidLidIntendedBusyStatus"),
        (.lidInternetAccountName, "PidLidInternetAccountName"),
        (.lidInternetAccountStamp, "PidLidInternetAccountStamp"),
        (.lidIsContactLinked, "PidLidIsContactLinked"),
        (.lidIsException, "PidLidIsException"),
        (.lidIsRecurring, "PidLidIsRecurring"),
        (.lidIsSilent, "PidLidIsSilent"),
        (.lidSingleInvite, "PidLidSingleInvite"),
        (.lidAllAttendeesList, "PidLidAllAttendeesList"),
        (.lidLinkedTaskItems, "PidLidLinkedTaskItems"),
        (.lidLocation, "PidLidLocation"),
        (.lidLogDocumentPosted, "PidLidLogDocumentPosted"),
        (.lidLogDocumentPrinted, "PidLidLogDocumentPrinted"),
        (.lidLogDocumentRouted, "PidLidLogDocumentRouted"),
        (.lidLogDocumentSaved, "PidLidLogDocumentSaved"),
        (.lidLogDuration, "PidLidLogDuration"),
        (.lidLogEnd, "PidLidLogEnd"),
        (.lidLogFlags, "PidLidLogFlags"),
        (.lidLogStart, "PidLidLogStart"),
        (.lidLogType, "PidLidLogType"),
        (.lidLogTypeDesc, "PidLidLogTypeDesc"),
        (.lidMeetingType, "PidLidMeetingType"),
        (.lidMeetingWorkspaceUrl, "PidLidMeetingWorkspaceUrl"),
        (.lidMonthInterval, "PidLidMonthInterval"),
        (.lidMonthOfYear, "PidLidMonthOfYear"),
        (.lidMonthOfYearMask, "PidLidMonthOfYearMask"),
        (.lidNetShowUrl, "PidLidNetShowUrl"),
        (.lidNoEndDateFlag, "PidLidNoEndDateFlag"),
        (.lidNonSendableBcc, "PidLidNonSendableBcc"),
        (.lidNonSendableCc, "PidLidNonSendableCc"),
        (.lidNonSendableTo, "PidLidNonSendableTo"),
        (.lidNonSendBccTrackStatus, "PidLidNonSendBccTrackStatus"),
        (.lidNonSendCcTrackStatus, "PidLidNonSendCcTrackStatus"),
        (.lidNonSendToTrackStatus, "PidLidNonSendToTrackStatus"),
        (.lidNoteColor, "PidLidNoteColor"),
        (.lidNoteHeight, "PidLidNoteHeight"),
        (.lidNoteWidth, "PidLidNoteWidth"),
        (.lidNoteX, "PidLidNoteX"),
        (.lidNoteY, "PidLidNoteY"),
        (.lidOccurrences, "PidLidOccurrences"),
        (.lidOldLocation, "PidLidOldLocation"),
        (.lidOldRecurrenceType, "PidLidOldRecurrenceType"),
        (.lidOldWhenEndWhole, "PidLidOldWhenEndWhole"),
        (.lidOldWhenStartWhole, "PidLidOldWhenStartWhole"),
        (.lidOnlinePassword, "PidLidOnlinePassword"),
        (.lidOptionalAttendees, "PidLidOptionalAttendees"),
        (.lidOrganizerAlias, "PidLidOrganizerAlias"),
        (.lidOriginalStoreEntryId, "PidLidOriginalStoreEntryId"),
        (.lidOtherAddress, "PidLidOtherAddress"),
        (.lidOtherAddressCountryCode, "PidLidOtherAddressCountryCode"),
        (.lidOwnerCriticalChange, "PidLidOwnerCriticalChange"),
        (.lidOwnerName, "PidLidOwnerName"),
        (.lidPendingStateForSiteMailboxDocument, "PidLidPendingStateForSiteMailboxDocument"),
        (.lidPercentComplete, "PidLidPercentComplete"),
        (.lidPostalAddressId, "PidLidPostalAddressId"),
        (.lidPostRssChannel, "PidLidPostRssChannel"),
        (.lidPostRssChannelLink, "PidLidPostRssChannelLink"),
        (.lidPostRssItemGuid, "PidLidPostRssItemGuid"),
        (.lidPostRssItemHash, "PidLidPostRssItemHash"),
        (.lidPostRssItemLink, "PidLidPostRssItemLink"),
        (.lidPostRssItemXml, "PidLidPostRssItemXml"),
        (.lidPostRssSubscription, "PidLidPostRssSubscription"),
        (.lidPrivate, "PidLidPrivate"),
        (.lidPromptSendUpdate, "PidLidPromptSendUpdate"),
        (.lidRecurrenceDuration, "PidLidRecurrenceDuration"),
        (.lidRecurrencePattern, "PidLidRecurrencePattern"),
        (.lidRecurrenceType, "PidLidRecurrenceType"),
        (.lidRecurring, "PidLidRecurring"),
        (.lidReferenceEntryId, "PidLidReferenceEntryId"),
        (.lidReminderDelta, "PidLidReminderDelta"),
        (.lidReminderFileParameter, "PidLidReminderFileParameter"),
        (.lidReminderOverride, "PidLidReminderOverride"),
        (.lidReminderPlaySound, "PidLidReminderPlaySound"),
        (.lidReminderSet, "PidLidReminderSet"),
        (.lidReminderSignalTime, "PidLidReminderSignalTime"),
        (.lidReminderTime, "PidLidReminderTime"),
        (.lidReminderTimeDate, "PidLidReminderTimeDate"),
        (.lidReminderTimeTime, "PidLidReminderTimeTime"),
        (.lidReminderType, "PidLidReminderType"),
        (.lidRemoteStatus, "PidLidRemoteStatus"),
        (.lidRequiredAttendees, "PidLidRequiredAttendees"),
        (.lidResourceAttendees, "PidLidResourceAttendees"),
        (.lidResponseStatus, "PidLidResponseStatus"),
        (.lidServerProcessed, "PidLidServerProcessed"),
        (.lidServerProcessingActions, "PidLidServerProcessingActions"),
        (.lidSharingAnonymity, "PidLidSharingAnonymity"),
        (.lidSharingBindingEntryId, "PidLidSharingBindingEntryId"),
        (.lidSharingBrowseUrl, "PidLidSharingBrowseUrl"),
        (.lidSharingCapabilities, "PidLidSharingCapabilities"),
        (.lidSharingConfigurationUrl, "PidLidSharingConfigurationUrl"),
        (.lidSharingDataRangeEnd, "PidLidSharingDataRangeEnd"),
        (.lidSharingDataRangeStart, "PidLidSharingDataRangeStart"),
        (.lidSharingDetail, "PidLidSharingDetail"),
        (.lidSharingExtensionXml, "PidLidSharingExtensionXml"),
        (.lidSharingFilter, "PidLidSharingFilter"),
        (.lidSharingFlags, "PidLidSharingFlags"),
        (.lidSharingFlavor, "PidLidSharingFlavor"),
        (.lidSharingFolderEntryId, "PidLidSharingFolderEntryId"),
        (.lidSharingIndexEntryId, "PidLidSharingIndexEntryId"),
        (.lidSharingInitiatorEntryId, "PidLidSharingInitiatorEntryId"),
        (.lidSharingInitiatorName, "PidLidSharingInitiatorName"),
        (.lidSharingInitiatorSmtp, "PidLidSharingInitiatorSmtp"),
        (.lidSharingInstanceGuid, "PidLidSharingInstanceGuid"),
        (.lidSharingLastAutoSyncTime, "PidLidSharingLastAutoSyncTime"),
        (.lidSharingLastSyncTime, "PidLidSharingLastSyncTime"),
        (.lidSharingLocalComment, "PidLidSharingLocalComment"),
        (.lidSharingLocalLastModificationTime, "PidLidSharingLocalLastModificationTime"),
        (.lidSharingLocalName, "PidLidSharingLocalName"),
        (.lidSharingLocalPath, "PidLidSharingLocalPath"),
        (.lidSharingLocalStoreUid, "PidLidSharingLocalStoreUid"),
        (.lidSharingLocalType, "PidLidSharingLocalType"),
        (.lidSharingLocalUid, "PidLidSharingLocalUid"),
        (.lidSharingOriginalMessageEntryId, "PidLidSharingOriginalMessageEntryId"),
        (.lidSharingParentBindingEntryId, "PidLidSharingParentBindingEntryId"),
        (.lidSharingParticipants, "PidLidSharingParticipants"),
        (.lidSharingPermissions, "PidLidSharingPermissions"),
        (.lidSharingProviderExtension, "PidLidSharingProviderExtension"),
        (.lidSharingProviderGuid, "PidLidSharingProviderGuid"),
        (.lidSharingProviderName, "PidLidSharingProviderName"),
        (.lidSharingProviderUrl, "PidLidSharingProviderUrl"),
        (.lidSharingRangeEnd, "PidLidSharingRangeEnd"),
        (.lidSharingRangeStart, "PidLidSharingRangeStart"),
        (.lidSharingReciprocation, "PidLidSharingReciprocation"),
        (.lidSharingRemoteByteSize, "PidLidSharingRemoteByteSize"),
        (.lidSharingRemoteComment, "PidLidSharingRemoteComment"),
        (.lidSharingRemoteCrc, "PidLidSharingRemoteCrc"),
        (.lidSharingRemoteLastModificationTime, "PidLidSharingRemoteLastModificationTime"),
        (.lidSharingRemoteMessageCount, "PidLidSharingRemoteMessageCount"),
        (.lidSharingRemoteName, "PidLidSharingRemoteName"),
        (.lidSharingRemotePass, "PidLidSharingRemotePass"),
        (.lidSharingRemotePath, "PidLidSharingRemotePath"),
        (.lidSharingRemoteStoreUid, "PidLidSharingRemoteStoreUid"),
        (.lidSharingRemoteType, "PidLidSharingRemoteType"),
        (.lidSharingRemoteUid, "PidLidSharingRemoteUid"),
        (.lidSharingRemoteUser, "PidLidSharingRemoteUser"),
        (.lidSharingRemoteVersion, "PidLidSharingRemoteVersion"),
        (.lidSharingResponseTime, "PidLidSharingResponseTime"),
        (.lidSharingResponseType, "PidLidSharingResponseType"),
        (.lidSharingRoamLog, "PidLidSharingRoamLog"),
        (.lidSharingStart, "PidLidSharingStart"),
        (.lidSharingStatus, "PidLidSharingStatus"),
        (.lidSharingStop, "PidLidSharingStop"),
        (.lidSharingSyncFlags, "PidLidSharingSyncFlags"),
        (.lidSharingSyncInterval, "PidLidSharingSyncInterval"),
        (.lidSharingTimeToLive, "PidLidSharingTimeToLive"),
        (.lidSharingTimeToLiveAuto, "PidLidSharingTimeToLiveAuto"),
        (.lidSharingWorkingHoursDays, "PidLidSharingWorkingHoursDays"),
        (.lidSharingWorkingHoursEnd, "PidLidSharingWorkingHoursEnd"),
        (.lidSharingWorkingHoursStart, "PidLidSharingWorkingHoursStart"),
        (.lidSharingWorkingHoursTimeZone, "PidLidSharingWorkingHoursTimeZone"),
        (.lidSideEffects, "PidLidSideEffects"),
        (.lidSingleBodyICal, "PidLidSingleBodyICal"),
        (.lidSmartNoAttach, "PidLidSmartNoAttach"),
        (.lidSpamOriginalFolder, "PidLidSpamOriginalFolder"),
        (.lidStartRecurrenceDate, "PidLidStartRecurrenceDate"),
        (.lidStartRecurrenceTime, "PidLidStartRecurrenceTime"),
        (.lidTaskAcceptanceState, "PidLidTaskAcceptanceState"),
        (.lidTaskAccepted, "PidLidTaskAccepted"),
        (.lidTaskActualEffort, "PidLidTaskActualEffort"),
        (.lidTaskAssigner, "PidLidTaskAssigner"),
        (.lidTaskAssigners, "PidLidTaskAssigners"),
        (.lidTaskComplete, "PidLidTaskComplete"),
        (.lidTaskCustomFlags, "PidLidTaskCustomFlags"),
        (.lidTaskDateCompleted, "PidLidTaskDateCompleted"),
        (.lidTaskDeadOccurrence, "PidLidTaskDeadOccurrence"),
        (.lidTaskDueDate, "PidLidTaskDueDate"),
        (.lidTaskEstimatedEffort, "PidLidTaskEstimatedEffort"),
        (.lidTaskFCreator, "PidLidTaskFCreator"),
        (.lidTaskFFixOffline, "PidLidTaskFFixOffline"),
        (.lidTaskFRecurring, "PidLidTaskFRecurring"),
        (.lidTaskGlobalId, "PidLidTaskGlobalId"),
        (.lidTaskHistory, "PidLidTaskHistory"),
        (.lidTaskLastDelegate, "PidLidTaskLastDelegate"),
        (.lidTaskLastUpdate, "PidLidTaskLastUpdate"),
        (.lidTaskLastUser, "PidLidTaskLastUser"),
        (.lidTaskMode, "PidLidTaskMode"),
        (.lidTaskMultipleRecipients, "PidLidTaskMultipleRecipients"),
        (.lidTaskNoCompute, "PidLidTaskNoCompute"),
        (.lidTaskOrdinal, "PidLidTaskOrdinal"),
        (.lidTaskOwner, "PidLidTaskOwner"),
        (.lidTaskOwnership, "PidLidTaskOwnership"),
        (.lidTaskRecurrence, "PidLidTaskRecurrence"),
        (.lidTaskResetReminder, "PidLidTaskResetReminder"),
        (.lidTaskRole, "PidLidTaskRole"),
        (.lidTaskStartDate, "PidLidTaskStartDate"),
        (.lidTaskState, "PidLidTaskState"),
        (.lidTaskStatus, "PidLidTaskStatus"),
        (.lidTaskStatusOnComplete, "PidLidTaskStatusOnComplete"),
        (.lidTaskUpdates, "PidLidTaskUpdates"),
        (.lidTaskVersion, "PidLidTaskVersion"),
        (.lidTeamTask, "PidLidTeamTask"),
        (.lidTimeZone, "PidLidTimeZone"),
        (.lidTimeZoneDescription, "PidLidTimeZoneDescription"),
        (.lidTimeZoneStruct, "PidLidTimeZoneStruct"),
        (.lidToAttendeesString, "PidLidToAttendeesString"),
        (.lidToDoOrdinalDate, "PidLidToDoOrdinalDate"),
        (.lidToDoSubOrdinal, "PidLidToDoSubOrdinal"),
        (.lidToDoTitle, "PidLidToDoTitle"),
        (.lidUseTnef, "PidLidUseTnef"),
        (.lidValidFlagStringProof, "PidLidValidFlagStringProof"),
        (.lidVerbResponse, "PidLidVerbResponse"),
        (.lidVerbStream, "PidLidVerbStream"),
        (.lidWeddingAnniversaryLocal, "PidLidWeddingAnniversaryLocal"),
        (.lidWeekInterval, "PidLidWeekInterval"),
        (.lidWhere, "PidLidWhere"),
        (.lidWorkAddress, "PidLidWorkAddress"),
        (.lidWorkAddressCity, "PidLidWorkAddressCity"),
        (.lidWorkAddressCountry, "PidLidWorkAddressCountry"),
        (.lidWorkAddressCountryCode, "PidLidWorkAddressCountryCode"),
        (.lidWorkAddressPostalCode, "PidLidWorkAddressPostalCode"),
        (.lidWorkAddressPostOfficeBox, "PidLidWorkAddressPostOfficeBox"),
        (.lidWorkAddressState, "PidLidWorkAddressState"),
        (.lidWorkAddressStreet, "PidLidWorkAddressStreet"),
        (.lidYearInterval, "PidLidYearInterval"),
        (.lidYomiCompanyName, "PidLidYomiCompanyName"),
        (.lidYomiFirstName, "PidLidYomiFirstName"),
        (.lidYomiLastName, "PidLidYomiLastName"),
        (.nameAcceptLanguage, "PidNameAcceptLanguage"),
        (.nameApplicationName, "PidNameApplicationName"),
        (.nameAttachmentMacContentType, "PidNameAttachmentMacContentType"),
        (.nameAttachmentMacInfo, "PidNameAttachmentMacInfo"),
        (.nameAttachmentOriginalPermissionType, "PidNameAttachmentOriginalPermissionType"),
        (.nameAttachmentPermissionType, "PidNameAttachmentPermissionType"),
        (.nameAttachmentProviderType, "PidNameAttachmentProviderType"),
        (.nameAudioNotes, "PidNameAudioNotes"),
        (.nameAuthor, "PidNameAuthor"),
        (.nameAutomaticSpeechRecognitionData, "PidNameAutomaticSpeechRecognitionData"),
        (.nameBirthdayContactAttributionDisplayName, "PidNameBirthdayContactAttributionDisplayName"),
        (.nameBirthdayContactEntryId, "PidNameBirthdayContactEntryId"),
        (.nameBirthdayContactPersonGuid, "PidNameBirthdayContactPersonGuid"),
        (.nameByteCount, "PidNameByteCount"),
        (.nameCalendarAttendeeRole, "PidNameCalendarAttendeeRole"),
        (.nameCalendarBusystatus, "PidNameCalendarBusystatus"),
        (.nameCalendarContact, "PidNameCalendarContact"),
        (.nameCalendarContactUrl, "PidNameCalendarContactUrl"),
        (.nameCalendarCreated, "PidNameCalendarCreated"),
        (.nameCalendarDescriptionUrl, "PidNameCalendarDescriptionUrl"),
        (.nameCalendarDuration, "PidNameCalendarDuration"),
        (.nameCalendarExceptionDate, "PidNameCalendarExceptionDate"),
        (.nameCalendarExceptionRule, "PidNameCalendarExceptionRule"),
        (.nameCalendarGeoLatitude, "PidNameCalendarGeoLatitude"),
        (.nameCalendarGeoLongitude, "PidNameCalendarGeoLongitude"),
        (.nameCalendarInstanceType, "PidNameCalendarInstanceType"),
        (.nameCalendarIsOrganizer, "PidNameCalendarIsOrganizer"),
        (.nameCalendarLastModified, "PidNameCalendarLastModified"),
        (.nameCalendarLocationUrl, "PidNameCalendarLocationUrl"),
        (.nameCalendarMeetingStatus, "PidNameCalendarMeetingStatus"),
        (.nameCalendarMethod, "PidNameCalendarMethod"),
        (.nameCalendarProductId, "PidNameCalendarProductId"),
        (.nameCalendarRecurrenceIdRange, "PidNameCalendarRecurrenceIdRange"),
        (.nameCalendarReminderOffset, "PidNameCalendarReminderOffset"),
        (.nameCalendarResources, "PidNameCalendarResources"),
        (.nameCalendarRsvp, "PidNameCalendarRsvp"),
        (.nameCalendarSequence, "PidNameCalendarSequence"),
        (.nameCalendarTimeZone, "PidNameCalendarTimeZone"),
        (.nameCalendarTimeZoneId, "PidNameCalendarTimeZoneId"),
        (.nameCalendarTransparent, "PidNameCalendarTransparent"),
        (.nameCalendarUid, "PidNameCalendarUid"),
        (.nameCalendarVersion, "PidNameCalendarVersion"),
        (.nameCategory, "PidNameCategory"),
        (.nameCharacterCount, "PidNameCharacterCount"),
        (.nameComments, "PidNameComments"),
        (.nameCompany, "PidNameCompany"),
        (.nameContentBase, "PidNameContentBase"),
        (.nameContentClass, "PidNameContentClass"),
        (.nameContentType, "PidNameContentType"),
        (.nameCreateDateTimeReadOnly, "PidNameCreateDateTimeReadOnly"),
        (.nameCrossReference, "PidNameCrossReference"),
        (.nameDavId, "PidNameDavId"),
        (.nameDavIsCollection, "PidNameDavIsCollection"),
        (.nameDavIsStructuredDocument, "PidNameDavIsStructuredDocument"),
        (.nameDavParentName, "PidNameDavParentName"),
        (.nameDavUid, "PidNameDavUid"),
        (.nameDocumentParts, "PidNameDocumentParts"),
        (.nameEditTime, "PidNameEditTime"),
        (.nameExchangeIntendedBusyStatus, "PidNameExchangeIntendedBusyStatus"),
        (.nameExchangeJunkEmailMoveStamp, "PidNameExchangeJunkEmailMoveStamp"),
        (.nameExchangeModifyExceptionStructure, "PidNameExchangeModifyExceptionStructure"),
        (.nameExchangeNoModifyExceptions, "PidNameExchangeNoModifyExceptions"),
        (.nameExchangePatternEnd, "PidNameExchangePatternEnd"),
        (.nameExchangePatternStart, "PidNameExchangePatternStart"),
        (.nameExchangeReminderInterval, "PidNameExchangeReminderInterval"),
        (.nameExchDatabaseSchema, "PidNameExchDatabaseSchema"),
        (.nameExchDataExpectedContentClass, "PidNameExchDataExpectedContentClass"),
        (.nameExchDataSchemaCollectionReference, "PidNameExchDataSchemaCollectionReference"),
        (.nameExtractedAddresses, "PidNameExtractedAddresses"),
        (.nameExtractedContacts, "PidNameExtractedContacts"),
        (.nameExtractedEmails, "PidNameExtractedEmails"),
        (.nameExtractedMeetings, "PidNameExtractedMeetings"),
        (.nameExtractedPhones, "PidNameExtractedPhones"),
        (.nameExtractedTasks, "PidNameExtractedTasks"),
        (.nameExtractedUrls, "PidNameExtractedUrls"),
        (.nameFrom, "PidNameFrom"),
        (.nameHeadingPairs, "PidNameHeadingPairs"),
        (.nameHiddenCount, "PidNameHiddenCount"),
        (.nameHttpmailCalendar, "PidNameHttpmailCalendar"),
        (.nameHttpmailHtmlDescription, "PidNameHttpmailHtmlDescription"),
        (.nameHttpmailSendMessage, "PidNameHttpmailSendMessage"),
        (.nameICalendarRecurrenceDate, "PidNameICalendarRecurrenceDate"),
        (.nameICalendarRecurrenceRule, "PidNameICalendarRecurrenceRule"),
        (.nameInternetSubject, "PidNameInternetSubject"),
        (.nameIsBirthdayContactWritable, "PidNameIsBirthdayContactWritable"),
        (.nameKeywords, "PidNameKeywords"),
        (.nameLastAuthor, "PidNameLastAuthor"),
        (.nameLastPrinted, "PidNameLastPrinted"),
        (.nameLastSaveDateTime, "PidNameLastSaveDateTime"),
        (.nameLineCount, "PidNameLineCount"),
        (.nameLinksDirty, "PidNameLinksDirty"),
        (.nameLocationUrl, "PidNameLocationUrl"),
        (.nameManager, "PidNameManager"),
        (.nameMeetingDoNotForward, "PidNameMeetingDoNotForward"),
        (.nameMSIPLabels, "PidNameMSIPLabels"),
        (.nameMultimediaClipCount, "PidNameMultimediaClipCount"),
        (.nameNoteCount, "PidNameNoteCount"),
        (.nameOMSAccountGuid, "PidNameOMSAccountGuid"),
        (.nameOMSMobileModel, "PidNameOMSMobileModel"),
        (.nameOMSScheduleTime, "PidNameOMSScheduleTime"),
        (.nameOMSServiceType, "PidNameOMSServiceType"),
        (.nameOMSSourceType, "PidNameOMSSourceType"),
        (.namePageCount, "PidNamePageCount"),
        (.nameParagraphCount, "PidNameParagraphCount"),
        (.namePhishingStamp, "PidNamePhishingStamp"),
        (.namePresentationFormat, "PidNamePresentationFormat"),
        (.nameQuarantineOriginalSender, "PidNameQuarantineOriginalSender"),
        (.nameRevisionNumber, "PidNameRevisionNumber"),
        (.nameRightsManagementLicense, "PidNameRightsManagementLicense"),
        (.nameScale, "PidNameScale"),
        (.nameSecurity, "PidNameSecurity"),
        (.nameSlideCount, "PidNameSlideCount"),
        (.nameSubject, "PidNameSubject"),
        (.nameTemplate, "PidNameTemplate"),
        (.nameThumbnail, "PidNameThumbnail"),
        (.nameTitle, "PidNameTitle"),
        (.nameWordCount, "PidNameWordCount"),
        (.nameXCallId, "PidNameXCallId"),
        (.nameXFaxNumberOfPages, "PidNameXFaxNumberOfPages"),
        (.nameXRequireProtectedPlayOnPhone, "PidNameXRequireProtectedPlayOnPhone"),
        (.nameXSenderTelephoneNumber, "PidNameXSenderTelephoneNumber"),
        (.nameXSharingBrowseUrl, "PidNameXSharingBrowseUrl"),
        (.nameXSharingCapabilities, "PidNameXSharingCapabilities"),
        (.nameXSharingConfigUrl, "PidNameXSharingConfigUrl"),
        (.nameXSharingExendedCaps, "PidNameXSharingExendedCaps"),
        (.nameXSharingFlavor, "PidNameXSharingFlavor"),
        (.nameXSharingInstanceGuid, "PidNameXSharingInstanceGuid"),
        (.nameXSharingLocalType, "PidNameXSharingLocalType"),
        (.nameXSharingProviderGuid, "PidNameXSharingProviderGuid"),
        (.nameXSharingProviderName, "PidNameXSharingProviderName"),
        (.nameXSharingProviderUrl, "PidNameXSharingProviderUrl"),
        (.nameXSharingRemoteName, "PidNameXSharingRemoteName"),
        (.nameXSharingRemotePath, "PidNameXSharingRemotePath"),
        (.nameXSharingRemoteStoreUid, "PidNameXSharingRemoteStoreUid"),
        (.nameXSharingRemoteType, "PidNameXSharingRemoteType"),
        (.nameXSharingRemoteUid, "PidNameXSharingRemoteUid"),
        (.nameXVoiceMessageAttachmentOrder, "PidNameXVoiceMessageAttachmentOrder"),
        (.nameXVoiceMessageDuration, "PidNameXVoiceMessageDuration"),
        (.nameXVoiceMessageSenderName, "PidNameXVoiceMessageSenderName"),
        (.lidRemoteEntryId, "PidLidRemoteEntryId"),
        (.lidRemoteMessageClass, "PidLidRemoteMessageClass"),
        (.lidRemoteTransport, "PidLidRemoteTransport"),
        (.lidRemoteTransferTime, "PidLidRemoteTransferTime"),
        (.lidRemoteTransferSize, "PidLidRemoteTransferSize"),
        (.lidRemoteSearchKey, "PidLidRemoteSearchKey"),
        (.lidRemoteAttachment, "PidLidRemoteAttachment"),
    ]
}
