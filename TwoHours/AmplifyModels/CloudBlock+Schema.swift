// swiftlint:disable all
import Amplify
import Foundation

extension CloudBlock {
  // MARK: - CodingKeys 
   public enum CodingKeys: String, ModelKey {
    case id
    case dayKey
    case startHour
    case title
    case editedAt
    case createdAt
    case updatedAt
  }
  
  public static let keys = CodingKeys.self
  //  MARK: - ModelSchema 
  
  public static let schema = defineSchema { model in
    let cloudBlock = CloudBlock.keys
    
    model.authRules = [
      rule(allow: .owner, ownerField: "owner", identityClaim: "cognito:username", provider: .userPools, operations: [.create, .update, .delete, .read])
    ]
    
    model.listPluralName = "CloudBlocks"
    model.syncPluralName = "CloudBlocks"
    
    model.attributes(
      .primaryKey(fields: [cloudBlock.id])
    )
    
    model.fields(
      .field(cloudBlock.id, is: .required, ofType: .string),
      .field(cloudBlock.dayKey, is: .required, ofType: .string),
      .field(cloudBlock.startHour, is: .required, ofType: .int),
      .field(cloudBlock.title, is: .required, ofType: .string),
      .field(cloudBlock.editedAt, is: .required, ofType: .dateTime),
      .field(cloudBlock.createdAt, is: .optional, isReadOnly: true, ofType: .dateTime),
      .field(cloudBlock.updatedAt, is: .optional, isReadOnly: true, ofType: .dateTime)
    )
    }
    public class Path: ModelPath<CloudBlock> { }
    
    public static var rootPath: PropertyContainerPath? { Path() }
}

extension CloudBlock: ModelIdentifiable {
  public typealias IdentifierFormat = ModelIdentifierFormat.Default
  public typealias IdentifierProtocol = DefaultModelIdentifier<Self>
}
extension ModelPath where ModelType == CloudBlock {
  public var id: FieldPath<String>   {
      string("id") 
    }
  public var dayKey: FieldPath<String>   {
      string("dayKey") 
    }
  public var startHour: FieldPath<Int>   {
      int("startHour") 
    }
  public var title: FieldPath<String>   {
      string("title") 
    }
  public var editedAt: FieldPath<Temporal.DateTime>   {
      datetime("editedAt") 
    }
  public var createdAt: FieldPath<Temporal.DateTime>   {
      datetime("createdAt") 
    }
  public var updatedAt: FieldPath<Temporal.DateTime>   {
      datetime("updatedAt") 
    }
}