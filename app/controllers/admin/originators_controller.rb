# frozen_string_literal: true

module Admin
  class OriginatorsController < BaseController
    def index
      @originators = Originator.includes(:originator_mappings, :originator_attributes).order(:name)
    end

    def show
      @originator = Originator.find(params[:id])
      @attributes = @originator.originator_attributes.order(:key)
      @variants = @originator.variants
      @combinations = @originator.combinations
      @papers = @originator.papers.order(:reference)
      @papers_total = @papers.count
      @papers = @papers.limit(200)
    end
  end
end
