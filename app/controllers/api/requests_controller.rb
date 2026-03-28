class Api::RequestsController < ApplicationController
  def create
  	binding.pry
    key = request.headers["Idempotency-Key"]

    return render json: { error: "Missing Idempotency-Key" }, status: 400 unless key

    req = Request.find_by(idempotency_key: key)
    return render json: req if req

    begin
      req = Request.create!(
        idempotency_key: key,
        payload: params.to_unsafe_h,
        status: "pending"
      )
    rescue ActiveRecord::RecordNotUnique
      req = Request.find_by!(idempotency_key: key)
      return render json: req
    end

    ProcessRequestJob.perform_later(req.id)

    render json: req, status: :accepted
  end

  def show
    render json: Request.find(params[:id])
  end

  def cancel
    req = Request.find(params[:id])

    return render json: { error: "Already processing" }, status: 422 if req.processing?

    req.update!(status: "cancelled")
    render json: req
  end
end
