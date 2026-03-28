class ProcessRequestJob < ApplicationJob
  queue_as :default

  retry_on StandardError, wait: :exponentially_longer, attempts: 5

  def perform(request_id)
    request = Request.find(request_id)

    return if request.completed? || request.cancelled?

    request.update!(status: "processing")

    result = process(request.payload)

    request.update!(
      status: "completed",
      result: result.to_json,
      processed_at: Time.current
    )

  rescue => e
    request.increment!(:retry_count)

    if request.retry_count >= 5
      request.update!(status: "failed")
    end

    Rails.logger.error("Request #{request.id} failed: #{e.message}")
    raise e
  end

  private

  def process(payload)
    sleep(2) # simulate delay

    {
      message: "Success",
      data: payload
    }
  end
end
