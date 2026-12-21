# frozen_string_literal: true

class GeoController < ApplicationController
  def index
    render action: 'index', layout: false
  end
end
