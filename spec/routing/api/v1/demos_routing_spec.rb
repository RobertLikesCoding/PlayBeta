require 'rails_helper'

RSpec.describe 'Api::V1::DemosController', type: :routing do
  describe 'routing' do
    it 'routes to #index' do
      expect(get: "/api/v1/demos").to route_to("api/v1/demos#index")
    end
    it 'routes to #show' do
      expect(get: "/api/v1/demos/1").to route_to("api/v1/demos#show", id: "1")
    end
  end
end
