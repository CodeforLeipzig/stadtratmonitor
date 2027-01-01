# frozen_string_literal: true

module Admin
  class OriginatorAttributesController < BaseController
    before_action :set_originator

    def create
      attribute = @originator.originator_attributes.build(attribute_params)
      if attribute.save
        redirect_to admin_originator_path(@originator), notice: "Attribut #{attribute.key} hinzugefügt."
      else
        redirect_to admin_originator_path(@originator), alert: attribute.errors.full_messages.to_sentence
      end
    end

    def destroy
      @originator.originator_attributes.find(params[:id]).destroy
      redirect_to admin_originator_path(@originator), notice: 'Attribut entfernt.'
    end

    private

    def set_originator
      @originator = Originator.find(params[:originator_id])
    end

    def attribute_params
      params.permit(:key, :value)
    end
  end
end
