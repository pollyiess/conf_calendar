require "rails_helper"

RSpec.describe ApplicationHelper, type: :helper do
  describe "#external_url" do
    context "когда ссылка начинается с http или https" do
      it "возвращает её без изменений" do
        expect(helper.external_url("https://example.com/a?b=1")).to eq("https://example.com/a?b=1")
        expect(helper.external_url("http://example.com")).to eq("http://example.com")
      end
    end

    context "когда ссылка опасная" do
      it "не пропускает javascript:" do
        expect(helper.external_url("javascript:alert(1)")).to be_nil
      end

      it "не пропускает data:" do
        expect(helper.external_url("data:text/html,<script>alert(1)</script>")).to be_nil
      end
    end

    context "когда ссылка пустая или некорректная" do
      it "возвращает nil для пустого значения" do
        expect(helper.external_url(nil)).to be_nil
        expect(helper.external_url("")).to be_nil
      end

      it "возвращает nil для адреса с пробелом" do
        expect(helper.external_url("http://exa mple.com")).to be_nil
      end
    end
  end
end
