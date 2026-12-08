require "rails_helper"

RSpec.describe Stripe::CheckoutSessionService do
  # host decides the domain of the Stripe success/cancel URLs.
  def host_for(host, port)
    stub_const("#{described_class}::HOST", host)
    stub_const("#{described_class}::PORT", port)
    described_class.new(order_placement: nil).send(:host)
  end

  it "uses a real domain as it is, without a trailing colon" do
    expect(host_for("drillcrew.work", nil)).to eq("drillcrew.work")
  end

  it "ignores the port for a real domain" do
    expect(host_for("drillcrew.work", 3000)).to eq("drillcrew.work")
  end

  it "adds the port for an IP address" do
    expect(host_for("127.0.0.1", 3000)).to eq("127.0.0.1:3000")
  end

  it "adds the port for localhost" do
    expect(host_for("localhost", 3000)).to eq("localhost:3000")
  end

  it "leaves a local host alone when there is no port" do
    expect(host_for("127.0.0.1", nil)).to eq("127.0.0.1")
  end
end
