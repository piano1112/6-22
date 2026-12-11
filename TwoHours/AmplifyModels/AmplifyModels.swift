// swiftlint:disable all
import Amplify
import Foundation

// Contains the set of classes that conforms to the `Model` protocol. 

final public class AmplifyModels: AmplifyModelRegistration {
  public let version: String = "9ea62fbc387ff43abc0aca069ea1a651"
  
  public func registerModels(registry: ModelRegistry.Type) {
    ModelRegistry.register(modelType: CloudBlock.self)
  }
}