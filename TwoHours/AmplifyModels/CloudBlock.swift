// swiftlint:disable all
import Amplify
import Foundation

public struct CloudBlock: Model {
  public let id: String
  public var dayKey: String
  public var startHour: Int
  public var title: String
  public var editedAt: Temporal.DateTime
  public var createdAt: Temporal.DateTime?
  public var updatedAt: Temporal.DateTime?
  
  public init(id: String = UUID().uuidString,
      dayKey: String,
      startHour: Int,
      title: String,
      editedAt: Temporal.DateTime) {
    self.init(id: id,
      dayKey: dayKey,
      startHour: startHour,
      title: title,
      editedAt: editedAt,
      createdAt: nil,
      updatedAt: nil)
  }
  internal init(id: String = UUID().uuidString,
      dayKey: String,
      startHour: Int,
      title: String,
      editedAt: Temporal.DateTime,
      createdAt: Temporal.DateTime? = nil,
      updatedAt: Temporal.DateTime? = nil) {
      self.id = id
      self.dayKey = dayKey
      self.startHour = startHour
      self.title = title
      self.editedAt = editedAt
      self.createdAt = createdAt
      self.updatedAt = updatedAt
  }
}