
class PostsController < ApplicationController
def index
  following_ids = current_user.following.pluck(:id)

  feed = Post.where(
    user_id: following_ids + [ current_user.id ]
  ).where(parent_id: nil)

  @per_page = 5
  @page = [ params[:page].to_i, 1 ].max

  @total_posts = feed.count
  @total_pages = [ (@total_posts.to_f / @per_page).ceil, 1 ].max

  @page = [ @page, @total_pages ].min

  offset = (@page - 1) * @per_page

  @posts = feed.includes(:user)
               .order(created_at: :desc, id: :desc)
               .limit(@per_page)
               .offset(offset)
end



  def show
    @post = Post.find(params[:id])
    @reply = Post.new
  end
  def new
    @post = Post.new
  end

  def create
    @post = current_user.posts.build(post_params)

    if @post.save
      redirect_to @post, notice: "Post created successfully."
    else
      render :new, status: :unprocessable_content
    end
  end


def edit
  @post = current_user.posts.find(params[:id])
end

def update
  @post = current_user.posts.find(params[:id])

  if @post.update(post_params)
    redirect_to @post, notice: "Post updated successfully."
  else
    render :edit, status: :unprocessable_content
  end
end

def destroy
  @post = current_user.posts.find(params[:id])
  @post.destroy!

  redirect_to posts_path, notice: "Post deleted successfully.",
                          status: :see_other
end


  private

  def post_params
    params.require(:post).permit(:content)
  end
end
