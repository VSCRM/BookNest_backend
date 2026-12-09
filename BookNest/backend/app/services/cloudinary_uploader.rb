require "net/http"
require "digest"
require "json"

# Uploads an image to Cloudinary (free tier) and returns its permanent
# https URL. Used instead of public/uploads because Render's disk is
# wiped on every deploy.
class CloudinaryUploader
  class UploadError < StandardError; end

  def self.configured?
    ENV["CLOUDINARY_CLOUD_NAME"].present? &&
      ENV["CLOUDINARY_API_KEY"].present? &&
      ENV["CLOUDINARY_API_SECRET"].present?
  end

  def self.upload(file, folder: "booknest/covers")
    cloud  = ENV.fetch("CLOUDINARY_CLOUD_NAME")
    key    = ENV.fetch("CLOUDINARY_API_KEY")
    secret = ENV.fetch("CLOUDINARY_API_SECRET")

    timestamp = Time.now.to_i.to_s
    to_sign   = "folder=#{folder}&timestamp=#{timestamp}"
    signature = Digest::SHA1.hexdigest(to_sign + secret)

    uri = URI("https://api.cloudinary.com/v1_1/#{cloud}/image/upload")
    req = Net::HTTP::Post.new(uri)
    req.set_form(
      [
        ["file", file.read, { filename: file.original_filename.to_s, content_type: file.content_type.to_s }],
        ["api_key", key],
        ["timestamp", timestamp],
        ["folder", folder],
        ["signature", signature]
      ],
      "multipart/form-data"
    )

    res = Net::HTTP.start(uri.host, uri.port, use_ssl: true, read_timeout: 30) { |http| http.request(req) }
    body = JSON.parse(res.body)
    raise UploadError, body.dig("error", "message") || "Cloudinary upload failed" unless res.is_a?(Net::HTTPSuccess)

    body.fetch("secure_url")
  end
end
