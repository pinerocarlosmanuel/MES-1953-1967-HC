class MakeResourceableOptionalOnResources < ActiveRecord::Migration[8.1]
  def change
    change_column_null :resources, :resourceable_type, true
    change_column_null :resources, :resourceable_id, true
  end
end
