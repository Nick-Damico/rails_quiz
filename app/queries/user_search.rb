class UserSearch < ApplicationSearch
  def filter_options
    Hash.new
  end

  def query
    scope = @scope

    scope = text_query(scope) if text_search.present?
    scope
  end

  def text_query(scope)
    scope.where("LOWER(username) LIKE :text", text: "%#{text_search.downcase}%")
  end

  private
end
