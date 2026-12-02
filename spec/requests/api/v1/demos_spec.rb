require 'rails_helper'

RSpec.describe "Api::V1::Demos", type: :request do
  let(:game_tester) { create(:game_tester) }

  describe "GET /index" do
    context 'when authenticated' do
      let!(:demos) { create_list(:submission, 2, status: 'live') }

      it "returns all available active demos" do
        get "/api/v1/demos", headers: authenticated_header(game_tester)

        json = JSON.parse(response.body)
        expect(response).to have_http_status(:success)
        expect(json["data"].count).to eq(2)
      end
    end

    context 'when not authenticated' do
      it "returns no demos" do
        get "/api/v1/demos/index"

        expect(response).to have_http_status(:unauthorized)
        json = JSON.parse(response.body)
        expect(json["error"]).to be_present
      end
    end
  end

  describe "GET /show" do
    # it "returns http success" do
    #   get "/api/v1/demos"
    #   expect(response).to have_http_status(:success)
    # end
  end
end
